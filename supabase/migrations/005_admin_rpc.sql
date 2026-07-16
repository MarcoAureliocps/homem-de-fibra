-- Homem de Fibra
-- Migration 005: RPCs seguras para o painel administrativo
-- Execute depois de 004_cron_jobs.sql.

begin;

-- ============================================================
-- 1. UTILITARIO PARA ARRAYS DE TEXTO RECEBIDAS EM JSON
-- ============================================================
create or replace function public.jsonb_text_array(input_value jsonb)
returns text[]
language sql
immutable
security invoker
set search_path = ''
as $$
  select coalesce(array_agg(item), '{}'::text[])
  from jsonb_array_elements_text(coalesce(input_value, '[]'::jsonb)) as values_list(item);
$$;

-- ============================================================
-- 2. CRIAR OU ATUALIZAR PRODUTO
-- Editores podem salvar rascunho ou enviar para revisao.
-- Somente administradores podem publicar diretamente.
-- ============================================================
create or replace function public.admin_save_product(
  p_payload jsonb,
  p_product_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  saved_id uuid;
  requested_status public.product_status;
  actor_id uuid := (select auth.uid());
  current_row public.products%rowtype;
begin
  if not public.is_staff() then
    raise exception 'Acesso negado: perfil editorial necessario.' using errcode = '42501';
  end if;

  if jsonb_typeof(p_payload) <> 'object' then
    raise exception 'p_payload precisa ser um objeto JSON.' using errcode = '22023';
  end if;

  requested_status := coalesce(
    nullif(p_payload ->> 'status', '')::public.product_status,
    'draft'::public.product_status
  );

  if requested_status = 'published' and not public.is_admin() then
    raise exception 'Somente administradores podem publicar produtos.' using errcode = '42501';
  end if;

  if p_product_id is null then
    if nullif(trim(p_payload ->> 'name'), '') is null then
      raise exception 'Nome do produto e obrigatorio.' using errcode = '23502';
    end if;

    if nullif(trim(p_payload ->> 'slug'), '') is null then
      raise exception 'Slug do produto e obrigatorio.' using errcode = '23502';
    end if;

    insert into public.products (
      brand_id,
      primary_category_id,
      name,
      slug,
      model,
      short_description,
      full_description,
      verdict,
      recommended_for,
      not_recommended_for,
      status,
      featured,
      published_at,
      created_by,
      updated_by
    ) values (
      nullif(p_payload ->> 'brand_id', '')::uuid,
      nullif(p_payload ->> 'primary_category_id', '')::uuid,
      trim(p_payload ->> 'name'),
      lower(trim(p_payload ->> 'slug')),
      nullif(trim(p_payload ->> 'model'), ''),
      nullif(trim(p_payload ->> 'short_description'), ''),
      nullif(trim(p_payload ->> 'full_description'), ''),
      nullif(trim(p_payload ->> 'verdict'), ''),
      public.jsonb_text_array(p_payload -> 'recommended_for'),
      public.jsonb_text_array(p_payload -> 'not_recommended_for'),
      requested_status,
      coalesce((p_payload ->> 'featured')::boolean, false),
      case when requested_status = 'published' then now() else null end,
      actor_id,
      actor_id
    )
    returning id into saved_id;
  else
    select *
    into current_row
    from public.products
    where id = p_product_id
    for update;

    if not found then
      raise exception 'Produto nao encontrado.' using errcode = 'P0002';
    end if;

    if not (p_payload ? 'status') then
      requested_status := current_row.status;
    end if;

    if requested_status = 'published' and not public.is_admin() then
      raise exception 'Somente administradores podem publicar produtos.' using errcode = '42501';
    end if;

    update public.products p
    set brand_id = case
          when p_payload ? 'brand_id' then nullif(p_payload ->> 'brand_id', '')::uuid
          else p.brand_id
        end,
        primary_category_id = case
          when p_payload ? 'primary_category_id' then nullif(p_payload ->> 'primary_category_id', '')::uuid
          else p.primary_category_id
        end,
        name = case
          when p_payload ? 'name' then coalesce(nullif(trim(p_payload ->> 'name'), ''), p.name)
          else p.name
        end,
        slug = case
          when p_payload ? 'slug' then coalesce(nullif(lower(trim(p_payload ->> 'slug')), ''), p.slug)
          else p.slug
        end,
        model = case
          when p_payload ? 'model' then nullif(trim(p_payload ->> 'model'), '')
          else p.model
        end,
        short_description = case
          when p_payload ? 'short_description' then nullif(trim(p_payload ->> 'short_description'), '')
          else p.short_description
        end,
        full_description = case
          when p_payload ? 'full_description' then nullif(trim(p_payload ->> 'full_description'), '')
          else p.full_description
        end,
        verdict = case
          when p_payload ? 'verdict' then nullif(trim(p_payload ->> 'verdict'), '')
          else p.verdict
        end,
        recommended_for = case
          when p_payload ? 'recommended_for' then public.jsonb_text_array(p_payload -> 'recommended_for')
          else p.recommended_for
        end,
        not_recommended_for = case
          when p_payload ? 'not_recommended_for' then public.jsonb_text_array(p_payload -> 'not_recommended_for')
          else p.not_recommended_for
        end,
        status = requested_status,
        featured = case
          when p_payload ? 'featured' then (p_payload ->> 'featured')::boolean
          else p.featured
        end,
        published_at = case
          when requested_status = 'published' then coalesce(p.published_at, now())
          else p.published_at
        end,
        updated_by = actor_id,
        updated_at = now()
    where p.id = p_product_id
    returning p.id into saved_id;
  end if;

  return saved_id;
end;
$$;

-- ============================================================
-- 3. CRIAR OU ATUALIZAR OFERTA
-- ============================================================
create or replace function public.admin_save_offer(
  p_payload jsonb,
  p_offer_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  saved_id uuid;
  requested_status public.offer_status;
  requested_availability public.availability_status;
  requested_source public.integration_type;
  actor_id uuid := (select auth.uid());
  current_row public.offers%rowtype;
  requested_verified_at timestamptz;
begin
  if not public.is_staff() then
    raise exception 'Acesso negado: perfil editorial necessario.' using errcode = '42501';
  end if;

  if jsonb_typeof(p_payload) <> 'object' then
    raise exception 'p_payload precisa ser um objeto JSON.' using errcode = '22023';
  end if;

  requested_status := coalesce(
    nullif(p_payload ->> 'status', '')::public.offer_status,
    'pending_verification'::public.offer_status
  );
  requested_availability := coalesce(
    nullif(p_payload ->> 'availability', '')::public.availability_status,
    'unknown'::public.availability_status
  );
  requested_source := coalesce(
    nullif(p_payload ->> 'last_update_source', '')::public.integration_type,
    'manual'::public.integration_type
  );
  requested_verified_at := nullif(p_payload ->> 'verified_at', '')::timestamptz;

  if requested_status = 'active' and requested_verified_at is null then
    requested_verified_at := now();
  end if;

  if p_offer_id is null then
    if nullif(p_payload ->> 'product_id', '') is null
       or nullif(p_payload ->> 'retailer_id', '') is null
       or nullif(trim(p_payload ->> 'destination_url'), '') is null
       or nullif(p_payload ->> 'current_price_cents', '') is null then
      raise exception 'Produto, loja, URL e preco atual sao obrigatorios.' using errcode = '23502';
    end if;

    insert into public.offers (
      product_id,
      product_variant_id,
      retailer_id,
      affiliate_program_id,
      external_product_id,
      destination_url,
      affiliate_url,
      currency,
      current_price_cents,
      previous_price_cents,
      shipping_price_cents,
      installment_count,
      installment_price_cents,
      availability,
      seller_name,
      seller_reputation,
      verified_at,
      expires_at,
      status,
      last_update_source,
      created_by,
      updated_by
    ) values (
      (p_payload ->> 'product_id')::uuid,
      nullif(p_payload ->> 'product_variant_id', '')::uuid,
      (p_payload ->> 'retailer_id')::uuid,
      nullif(p_payload ->> 'affiliate_program_id', '')::uuid,
      nullif(trim(p_payload ->> 'external_product_id'), ''),
      trim(p_payload ->> 'destination_url'),
      nullif(trim(p_payload ->> 'affiliate_url'), ''),
      upper(coalesce(nullif(p_payload ->> 'currency', ''), 'BRL'))::char(3),
      (p_payload ->> 'current_price_cents')::bigint,
      nullif(p_payload ->> 'previous_price_cents', '')::bigint,
      nullif(p_payload ->> 'shipping_price_cents', '')::bigint,
      nullif(p_payload ->> 'installment_count', '')::smallint,
      nullif(p_payload ->> 'installment_price_cents', '')::bigint,
      requested_availability,
      nullif(trim(p_payload ->> 'seller_name'), ''),
      nullif(p_payload ->> 'seller_reputation', '')::numeric(4,2),
      requested_verified_at,
      nullif(p_payload ->> 'expires_at', '')::timestamptz,
      requested_status,
      requested_source,
      actor_id,
      actor_id
    )
    returning id into saved_id;
  else
    select *
    into current_row
    from public.offers
    where id = p_offer_id
    for update;

    if not found then
      raise exception 'Oferta nao encontrada.' using errcode = 'P0002';
    end if;

    if not (p_payload ? 'status') then
      requested_status := current_row.status;
    end if;
    if not (p_payload ? 'availability') then
      requested_availability := current_row.availability;
    end if;
    if not (p_payload ? 'last_update_source') then
      requested_source := current_row.last_update_source;
    end if;
    if not (p_payload ? 'verified_at') then
      requested_verified_at := current_row.verified_at;
    end if;
    if requested_status = 'active' and requested_verified_at is null then
      requested_verified_at := now();
    end if;

    update public.offers o
    set product_id = case
          when p_payload ? 'product_id' then (p_payload ->> 'product_id')::uuid
          else o.product_id
        end,
        product_variant_id = case
          when p_payload ? 'product_variant_id' then nullif(p_payload ->> 'product_variant_id', '')::uuid
          else o.product_variant_id
        end,
        retailer_id = case
          when p_payload ? 'retailer_id' then (p_payload ->> 'retailer_id')::uuid
          else o.retailer_id
        end,
        affiliate_program_id = case
          when p_payload ? 'affiliate_program_id' then nullif(p_payload ->> 'affiliate_program_id', '')::uuid
          else o.affiliate_program_id
        end,
        external_product_id = case
          when p_payload ? 'external_product_id' then nullif(trim(p_payload ->> 'external_product_id'), '')
          else o.external_product_id
        end,
        destination_url = case
          when p_payload ? 'destination_url' then coalesce(nullif(trim(p_payload ->> 'destination_url'), ''), o.destination_url)
          else o.destination_url
        end,
        affiliate_url = case
          when p_payload ? 'affiliate_url' then nullif(trim(p_payload ->> 'affiliate_url'), '')
          else o.affiliate_url
        end,
        currency = case
          when p_payload ? 'currency' then upper(p_payload ->> 'currency')::char(3)
          else o.currency
        end,
        current_price_cents = case
          when p_payload ? 'current_price_cents' then (p_payload ->> 'current_price_cents')::bigint
          else o.current_price_cents
        end,
        previous_price_cents = case
          when p_payload ? 'previous_price_cents' then nullif(p_payload ->> 'previous_price_cents', '')::bigint
          else o.previous_price_cents
        end,
        shipping_price_cents = case
          when p_payload ? 'shipping_price_cents' then nullif(p_payload ->> 'shipping_price_cents', '')::bigint
          else o.shipping_price_cents
        end,
        installment_count = case
          when p_payload ? 'installment_count' then nullif(p_payload ->> 'installment_count', '')::smallint
          else o.installment_count
        end,
        installment_price_cents = case
          when p_payload ? 'installment_price_cents' then nullif(p_payload ->> 'installment_price_cents', '')::bigint
          else o.installment_price_cents
        end,
        availability = requested_availability,
        seller_name = case
          when p_payload ? 'seller_name' then nullif(trim(p_payload ->> 'seller_name'), '')
          else o.seller_name
        end,
        seller_reputation = case
          when p_payload ? 'seller_reputation' then nullif(p_payload ->> 'seller_reputation', '')::numeric(4,2)
          else o.seller_reputation
        end,
        verified_at = requested_verified_at,
        expires_at = case
          when p_payload ? 'expires_at' then nullif(p_payload ->> 'expires_at', '')::timestamptz
          else o.expires_at
        end,
        status = requested_status,
        last_update_source = requested_source,
        updated_by = actor_id,
        updated_at = now()
    where o.id = p_offer_id
    returning o.id into saved_id;
  end if;

  return saved_id;
end;
$$;

-- ============================================================
-- 4. REGISTRAR RESULTADO DE VERIFICACAO DE OFERTA
-- ============================================================
create or replace function public.admin_record_offer_verification(
  p_offer_id uuid,
  p_status_code integer default null,
  p_observed_price_cents bigint default null,
  p_observed_shipping_cents bigint default null,
  p_observed_availability public.availability_status default null,
  p_raw_response jsonb default null,
  p_error_message text default null,
  p_source public.integration_type default 'manual',
  p_apply_changes boolean default true
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_offer public.offers%rowtype;
  next_status public.offer_status;
  effective_availability public.availability_status;
  price_changed boolean := false;
begin
  if not public.is_staff() then
    raise exception 'Acesso negado: perfil editorial necessario.' using errcode = '42501';
  end if;

  select *
  into current_offer
  from public.offers
  where id = p_offer_id
  for update;

  if not found then
    raise exception 'Oferta nao encontrada.' using errcode = 'P0002';
  end if;

  insert into public.offer_verifications (
    offer_id,
    status_code,
    observed_price_cents,
    observed_shipping_cents,
    observed_availability,
    raw_response,
    error_message,
    checked_at,
    source
  ) values (
    p_offer_id,
    p_status_code,
    p_observed_price_cents,
    p_observed_shipping_cents,
    p_observed_availability,
    p_raw_response,
    nullif(trim(p_error_message), ''),
    now(),
    p_source
  );

  effective_availability := coalesce(p_observed_availability, current_offer.availability);
  price_changed := p_observed_price_cents is not null
    and p_observed_price_cents <> current_offer.current_price_cents;

  if nullif(trim(p_error_message), '') is not null
     or coalesce(p_status_code, 200) >= 400 then
    next_status := case
      when p_status_code in (404, 410) then 'unavailable'::public.offer_status
      else 'pending_verification'::public.offer_status
    end;
  elsif effective_availability = 'out_of_stock' then
    next_status := 'unavailable';
  elsif p_observed_price_cents is null then
    next_status := 'pending_verification';
  elsif price_changed and not p_apply_changes then
    next_status := 'price_changed';
  else
    next_status := 'active';
  end if;

  update public.offers
  set previous_price_cents = case
        when p_apply_changes and price_changed then current_price_cents
        else previous_price_cents
      end,
      current_price_cents = case
        when p_apply_changes and p_observed_price_cents is not null then p_observed_price_cents
        else current_price_cents
      end,
      shipping_price_cents = case
        when p_apply_changes and p_observed_shipping_cents is not null then p_observed_shipping_cents
        else shipping_price_cents
      end,
      availability = effective_availability,
      verified_at = case
        when nullif(trim(p_error_message), '') is null
         and coalesce(p_status_code, 200) < 400
        then now()
        else verified_at
      end,
      status = next_status,
      last_update_source = p_source,
      updated_by = (select auth.uid()),
      updated_at = now()
  where id = p_offer_id;

  return jsonb_build_object(
    'offer_id', p_offer_id,
    'status', next_status,
    'price_changed', price_changed,
    'changes_applied', p_apply_changes,
    'observed_price_cents', p_observed_price_cents,
    'observed_availability', effective_availability,
    'verified_at', now()
  );
end;
$$;

-- ============================================================
-- 5. PUBLICAR AVALIACAO E CONTEUDO
-- ============================================================
create or replace function public.admin_publish_review(p_review_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  published_id uuid;
begin
  if not public.is_admin() then
    raise exception 'Somente administradores podem publicar avaliacoes.' using errcode = '42501';
  end if;

  if not exists (
    select 1
    from public.editorial_reviews er
    join public.products p on p.id = er.product_id
    where er.id = p_review_id
      and p.status = 'published'
  ) then
    raise exception 'A avaliacao nao existe ou o produto ainda nao esta publicado.' using errcode = 'P0002';
  end if;

  update public.editorial_reviews
  set status = 'published',
      published_at = coalesce(published_at, now()),
      updated_at = now()
  where id = p_review_id
  returning id into published_id;

  return published_id;
end;
$$;

create or replace function public.admin_publish_content(p_content_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  published_id uuid;
begin
  if not public.is_admin() then
    raise exception 'Somente administradores podem publicar conteudos.' using errcode = '42501';
  end if;

  update public.content_posts
  set status = 'published',
      published_at = coalesce(published_at, now()),
      updated_at = now()
  where id = p_content_id
  returning id into published_id;

  if published_id is null then
    raise exception 'Conteudo nao encontrado.' using errcode = 'P0002';
  end if;

  return published_id;
end;
$$;

-- ============================================================
-- 6. ALTERAR PAPEL OU STATUS DE UM PERFIL
-- Somente superadministrador. Impede remover o ultimo superadmin ativo.
-- ============================================================
create or replace function public.admin_set_profile_access(
  p_user_id uuid,
  p_role public.app_role,
  p_status public.account_status default 'active'
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_role public.app_role;
  current_status public.account_status;
  active_super_admins integer;
begin
  if not public.has_any_role(array['super_admin']::public.app_role[]) then
    raise exception 'Somente superadministradores podem alterar acessos.' using errcode = '42501';
  end if;

  select role, status
  into current_role, current_status
  from public.profiles
  where id = p_user_id
  for update;

  if not found then
    raise exception 'Perfil nao encontrado.' using errcode = 'P0002';
  end if;

  if current_role = 'super_admin'
     and current_status = 'active'
     and (p_role <> 'super_admin' or p_status <> 'active') then
    select count(*)
    into active_super_admins
    from public.profiles
    where role = 'super_admin'
      and status = 'active';

    if active_super_admins <= 1 then
      raise exception 'Nao e permitido remover o ultimo superadministrador ativo.' using errcode = '23514';
    end if;
  end if;

  update public.profiles
  set role = p_role,
      status = p_status,
      updated_at = now()
  where id = p_user_id;

  return p_user_id;
end;
$$;

-- ============================================================
-- 7. RESUMO DO DASHBOARD
-- ============================================================
create or replace function public.admin_dashboard_summary()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  result jsonb;
begin
  if not public.is_staff() then
    raise exception 'Acesso negado: perfil editorial necessario.' using errcode = '42501';
  end if;

  select jsonb_build_object(
    'products', jsonb_build_object(
      'total', (select count(*) from public.products),
      'published', (select count(*) from public.products where status = 'published'),
      'in_review', (select count(*) from public.products where status = 'in_review'),
      'draft', (select count(*) from public.products where status = 'draft')
    ),
    'offers', jsonb_build_object(
      'total', (select count(*) from public.offers),
      'active', (select count(*) from public.offers where status = 'active'),
      'pending_verification', (select count(*) from public.offers where status = 'pending_verification'),
      'unavailable', (select count(*) from public.offers where status = 'unavailable'),
      'expired', (select count(*) from public.offers where status = 'expired')
    ),
    'content', jsonb_build_object(
      'published', (select count(*) from public.content_posts where status = 'published'),
      'in_review', (select count(*) from public.content_posts where status = 'in_review')
    ),
    'audience', jsonb_build_object(
      'club_active', (select count(*) from public.newsletter_subscriptions where status = 'active'),
      'price_alerts_active', (select count(*) from public.price_alerts where status = 'active'),
      'favorites', (select count(*) from public.favorites)
    ),
    'last_30_days', jsonb_build_object(
      'outbound_clicks', (
        select count(*)
        from public.click_events
        where created_at >= now() - interval '30 days'
      ),
      'new_club_members', (
        select count(*)
        from public.newsletter_subscriptions
        where created_at >= now() - interval '30 days'
      )
    ),
    'generated_at', now()
  ) into result;

  return result;
end;
$$;

-- ============================================================
-- 8. FILA DE OFERTAS QUE PRECISAM DE ATENCAO
-- ============================================================
create or replace function public.admin_offer_health(
  p_limit integer default 100
)
returns table (
  offer_id uuid,
  product_name text,
  retailer_name text,
  status public.offer_status,
  current_price_cents bigint,
  availability public.availability_status,
  verified_at timestamptz,
  hours_since_verification numeric
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.is_staff() then
    raise exception 'Acesso negado: perfil editorial necessario.' using errcode = '42501';
  end if;

  return query
  select
    o.id,
    p.name,
    r.name,
    o.status,
    o.current_price_cents,
    o.availability,
    o.verified_at,
    round(extract(epoch from (now() - o.verified_at)) / 3600.0, 1)
  from public.offers o
  join public.products p on p.id = o.product_id
  join public.retailers r on r.id = o.retailer_id
  where o.status in ('pending_verification', 'price_changed', 'unavailable', 'expired')
     or o.verified_at is null
     or o.verified_at < now() - interval '48 hours'
  order by
    case o.status
      when 'price_changed' then 1
      when 'pending_verification' then 2
      when 'unavailable' then 3
      when 'expired' then 4
      else 5
    end,
    o.verified_at asc nulls first
  limit least(greatest(coalesce(p_limit, 100), 1), 500);
end;
$$;

-- ============================================================
-- 9. PRIVILEGIOS
-- ============================================================
revoke all on function public.jsonb_text_array(jsonb) from public, anon, authenticated;
revoke all on function public.admin_save_product(jsonb, uuid) from public, anon;
revoke all on function public.admin_save_offer(jsonb, uuid) from public, anon;
revoke all on function public.admin_record_offer_verification(uuid, integer, bigint, bigint, public.availability_status, jsonb, text, public.integration_type, boolean) from public, anon;
revoke all on function public.admin_publish_review(uuid) from public, anon;
revoke all on function public.admin_publish_content(uuid) from public, anon;
revoke all on function public.admin_set_profile_access(uuid, public.app_role, public.account_status) from public, anon;
revoke all on function public.admin_dashboard_summary() from public, anon;
revoke all on function public.admin_offer_health(integer) from public, anon;

grant execute on function public.admin_save_product(jsonb, uuid) to authenticated;
grant execute on function public.admin_save_offer(jsonb, uuid) to authenticated;
grant execute on function public.admin_record_offer_verification(uuid, integer, bigint, bigint, public.availability_status, jsonb, text, public.integration_type, boolean) to authenticated;
grant execute on function public.admin_publish_review(uuid) to authenticated;
grant execute on function public.admin_publish_content(uuid) to authenticated;
grant execute on function public.admin_set_profile_access(uuid, public.app_role, public.account_status) to authenticated;
grant execute on function public.admin_dashboard_summary() to authenticated;
grant execute on function public.admin_offer_health(integer) to authenticated;

commit;
