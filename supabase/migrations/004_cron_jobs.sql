-- Homem de Fibra
-- Migration 004: rotinas operacionais e agendamentos
-- Execute depois de 003_storage_policies.sql.
--
-- Antes de ativar o envio real de e-mails, cadastre no Supabase Vault:
--   select vault.create_secret('https://SEU-PROJETO.supabase.co', 'project_url');
--   select vault.create_secret('SUA_PUBLISHABLE_KEY', 'publishable_key');
--
-- A Edge Function esperada por esta migration chama-se:
--   process-email-outbox
--
-- Sem esses segredos, o cron de e-mail encerra silenciosamente sem fazer
-- requisicao externa. As demais rotinas continuam funcionando.

begin;

create extension if not exists pg_cron;
create extension if not exists pg_net with schema extensions;

-- ============================================================
-- 1. EXPIRAR OFERTAS COM DATA ENCERRADA
-- ============================================================
create or replace function public.expire_due_offers()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  affected_count integer;
begin
  if not pg_try_advisory_xact_lock(hashtext('hdf.expire_due_offers')) then
    return 0;
  end if;

  update public.offers
  set status = 'expired',
      updated_at = now()
  where status = 'active'
    and expires_at is not null
    and expires_at <= now();

  get diagnostics affected_count = row_count;
  return affected_count;
end;
$$;

-- ============================================================
-- 2. MARCAR OFERTAS ANTIGAS PARA NOVA VERIFICACAO
-- ============================================================
create or replace function public.mark_stale_offers()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  stale_after_hours integer := 72;
  affected_count integer;
begin
  if not pg_try_advisory_xact_lock(hashtext('hdf.mark_stale_offers')) then
    return 0;
  end if;

  select coalesce((s.value #>> '{}')::integer, 72)
  into stale_after_hours
  from public.system_settings s
  where s.key = 'offer_stale_after_hours';

  stale_after_hours := coalesce(stale_after_hours, 72);
  stale_after_hours := greatest(stale_after_hours, 1);

  update public.offers
  set status = 'pending_verification',
      updated_at = now()
  where status = 'active'
    and verified_at < now() - make_interval(hours => stale_after_hours)
    and (expires_at is null or expires_at > now());

  get diagnostics affected_count = row_count;
  return affected_count;
end;
$$;

-- ============================================================
-- 3. ENFILEIRAR ALERTAS DE PRECO
-- O alerta dispara uma vez e muda para "triggered". O usuario pode
-- reativar ou alterar o preco-alvo posteriormente.
-- ============================================================
create or replace function public.queue_price_alert_emails()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  queued_count integer := 0;
begin
  if not pg_try_advisory_xact_lock(hashtext('hdf.queue_price_alert_emails')) then
    return 0;
  end if;

  with eligible as materialized (
    select
      pa.id as alert_id,
      pa.user_id,
      pa.product_id,
      pa.target_price_cents,
      best.offer_id,
      best.current_price_cents,
      best.shipping_price_cents,
      best.total_price_cents,
      best.currency,
      p.name as product_name,
      p.slug as product_slug,
      r.name as retailer_name,
      au.email
    from public.price_alerts pa
    join public.products p
      on p.id = pa.product_id
     and p.status = 'published'
    join public.current_best_offers_view best
      on best.product_id = pa.product_id
    join public.retailers r
      on r.id = best.retailer_id
    join auth.users au
      on au.id = pa.user_id
    left join public.notification_preferences np
      on np.user_id = pa.user_id
    where pa.status = 'active'
      and pa.channel = 'email'
      and best.total_price_cents <= pa.target_price_cents
      and nullif(trim(au.email), '') is not null
      and coalesce(np.price_alert_email, true) = true
  ), queued as (
    insert into public.email_outbox (
      recipient,
      template,
      payload,
      status,
      scheduled_at
    )
    select
      lower(trim(e.email)),
      'price-alert',
      jsonb_build_object(
        'alert_id', e.alert_id,
        'user_id', e.user_id,
        'product_id', e.product_id,
        'product_name', e.product_name,
        'product_slug', e.product_slug,
        'offer_id', e.offer_id,
        'retailer_name', e.retailer_name,
        'target_price_cents', e.target_price_cents,
        'current_price_cents', e.current_price_cents,
        'shipping_price_cents', e.shipping_price_cents,
        'total_price_cents', e.total_price_cents,
        'currency', e.currency,
        'product_path', '/produto/' || e.product_slug
      ),
      'pending',
      now()
    from eligible e
    returning id
  )
  update public.price_alerts pa
  set status = 'triggered',
      last_notified_at = now(),
      last_notified_price_cents = e.total_price_cents,
      updated_at = now()
  from eligible e
  where pa.id = e.alert_id;

  get diagnostics queued_count = row_count;
  return queued_count;
end;
$$;

-- ============================================================
-- 4. RECUPERAR E-MAILS PRESOS EM PROCESSAMENTO
-- ============================================================
create or replace function public.recover_stuck_email_outbox(
  stuck_after_minutes integer default 15
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  affected_count integer;
  safe_minutes integer := greatest(coalesce(stuck_after_minutes, 15), 5);
begin
  if not pg_try_advisory_xact_lock(hashtext('hdf.recover_stuck_email_outbox')) then
    return 0;
  end if;

  update public.email_outbox
  set status = 'failed',
      processing_started_at = null,
      last_error = concat_ws(
        ' | ',
        nullif(last_error, ''),
        'Processamento interrompido ou excedeu o tempo limite.'
      ),
      updated_at = now()
  where status = 'processing'
    and processing_started_at < now() - make_interval(mins => safe_minutes);

  get diagnostics affected_count = row_count;
  return affected_count;
end;
$$;

-- ============================================================
-- 5. CHAMAR EDGE FUNCTION SOMENTE QUANDO O VAULT ESTIVER CONFIGURADO
-- ============================================================
create or replace function public.invoke_configured_edge_function(
  function_name text,
  request_body jsonb default '{}'::jsonb
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  project_url text;
  publishable_key text;
  request_id bigint;
begin
  if nullif(trim(function_name), '') is null then
    raise exception 'function_name nao pode ser vazio';
  end if;

  select ds.decrypted_secret
  into project_url
  from vault.decrypted_secrets ds
  where ds.name = 'project_url'
  limit 1;

  select ds.decrypted_secret
  into publishable_key
  from vault.decrypted_secrets ds
  where ds.name = 'publishable_key'
  limit 1;

  if nullif(trim(project_url), '') is null
     or nullif(trim(publishable_key), '') is null then
    return null;
  end if;

  select net.http_post(
    url := rtrim(project_url, '/') || '/functions/v1/' || function_name,
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'apikey', publishable_key,
      'Authorization', 'Bearer ' || publishable_key
    ),
    body := coalesce(request_body, '{}'::jsonb)
  )
  into request_id;

  return request_id;
end;
$$;

-- ============================================================
-- 6. PRIVILEGIOS DAS FUNCOES OPERACIONAIS
-- ============================================================
revoke all on function public.expire_due_offers() from public, anon, authenticated;
revoke all on function public.mark_stale_offers() from public, anon, authenticated;
revoke all on function public.queue_price_alert_emails() from public, anon, authenticated;
revoke all on function public.recover_stuck_email_outbox(integer) from public, anon, authenticated;
revoke all on function public.invoke_configured_edge_function(text, jsonb) from public, anon, authenticated;

-- ============================================================
-- 7. AGENDAMENTOS
-- Remove jobs homonimos para tornar esta migration reaplicavel.
-- ============================================================
do $$
declare
  existing_job record;
begin
  for existing_job in
    select j.jobid
    from cron.job j
    where j.jobname in (
      'hdf-expire-offers',
      'hdf-mark-stale-offers',
      'hdf-queue-price-alerts',
      'hdf-recover-email-outbox',
      'hdf-process-email-outbox'
    )
  loop
    perform cron.unschedule(existing_job.jobid);
  end loop;

  perform cron.schedule(
    'hdf-expire-offers',
    '*/15 * * * *',
    $job$select public.expire_due_offers();$job$
  );

  perform cron.schedule(
    'hdf-mark-stale-offers',
    '17 * * * *',
    $job$select public.mark_stale_offers();$job$
  );

  perform cron.schedule(
    'hdf-queue-price-alerts',
    '27 * * * *',
    $job$select public.queue_price_alert_emails();$job$
  );

  perform cron.schedule(
    'hdf-recover-email-outbox',
    '*/10 * * * *',
    $job$select public.recover_stuck_email_outbox(15);$job$
  );

  perform cron.schedule(
    'hdf-process-email-outbox',
    '*/5 * * * *',
    $job$
      select public.invoke_configured_edge_function(
        'process-email-outbox',
        jsonb_build_object('triggered_at', now())
      );
    $job$
  );
end;
$$;

commit;
