-- Homem de Fibra
-- Migration 001: schema inicial do MVP
-- Destino: Supabase PostgreSQL
-- Execute em um projeto novo pelo SQL Editor ou Supabase CLI.

begin;

-- ============================================================
-- 1. EXTENSOES
-- ============================================================
create extension if not exists pgcrypto with schema extensions;
create extension if not exists unaccent with schema extensions;
create extension if not exists pg_trgm with schema extensions;

-- ============================================================
-- 2. TIPOS
-- ============================================================
create type public.app_role as enum (
  'customer',
  'editor',
  'admin',
  'super_admin'
);

create type public.account_status as enum (
  'active',
  'suspended',
  'disabled'
);

create type public.product_status as enum (
  'draft',
  'in_review',
  'published',
  'archived'
);

create type public.offer_status as enum (
  'pending_verification',
  'active',
  'price_changed',
  'expired',
  'unavailable',
  'rejected',
  'archived'
);

create type public.availability_status as enum (
  'in_stock',
  'out_of_stock',
  'preorder',
  'unknown'
);

create type public.integration_type as enum (
  'manual',
  'csv',
  'api',
  'feed',
  'deep_link'
);

create type public.review_status as enum (
  'draft',
  'in_review',
  'published',
  'archived'
);

create type public.content_type as enum (
  'buying_guide',
  'comparison',
  'product_review',
  'worth_it',
  'article',
  'brand_story',
  'gift_guide'
);

create type public.content_status as enum (
  'draft',
  'in_review',
  'published',
  'archived'
);

create type public.alert_status as enum (
  'active',
  'paused',
  'triggered',
  'disabled'
);

create type public.notification_channel as enum (
  'email',
  'whatsapp'
);

create type public.outbox_status as enum (
  'pending',
  'processing',
  'sent',
  'failed',
  'cancelled'
);

create type public.integration_run_status as enum (
  'running',
  'success',
  'partial',
  'failed'
);

-- ============================================================
-- 3. FUNCOES UTILITARIAS
-- ============================================================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ============================================================
-- 4. PERFIS E AUTORIZACAO
-- ============================================================
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 2 and 100),
  avatar_url text,
  role public.app_role not null default 'customer',
  status public.account_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      'Novo membro'
    )
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

create or replace function public.has_any_role(allowed_roles public.app_role[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = (select auth.uid())
      and p.status = 'active'
      and p.role = any(allowed_roles)
  );
$$;

create or replace function public.is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.has_any_role(
    array['editor', 'admin', 'super_admin']::public.app_role[]
  );
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.has_any_role(
    array['admin', 'super_admin']::public.app_role[]
  );
$$;

-- ============================================================
-- 5. CATALOGO
-- ============================================================
create table public.brands (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text,
  logo_url text,
  website_url text,
  is_house_brand boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint brands_name_unique unique (name)
);

create trigger brands_set_updated_at
before update on public.brands
for each row execute function public.set_updated_at();

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid references public.categories(id) on delete restrict,
  name text not null,
  slug text not null unique,
  description text,
  image_url text,
  icon_name text,
  position integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint categories_not_self_parent check (parent_id is null or parent_id <> id)
);

create trigger categories_set_updated_at
before update on public.categories
for each row execute function public.set_updated_at();

create table public.products (
  id uuid primary key default gen_random_uuid(),
  brand_id uuid references public.brands(id) on delete set null,
  primary_category_id uuid references public.categories(id) on delete set null,
  name text not null,
  slug text not null unique,
  model text,
  short_description text,
  full_description text,
  verdict text,
  recommended_for text[] not null default '{}',
  not_recommended_for text[] not null default '{}',
  status public.product_status not null default 'draft',
  featured boolean not null default false,
  search_vector tsvector not null default ''::tsvector,
  published_at timestamptz,
  created_by uuid references public.profiles(id) on delete set null,
  updated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint products_published_at_required check (
    status <> 'published' or published_at is not null
  )
);

create trigger products_set_updated_at
before update on public.products
for each row execute function public.set_updated_at();

create or replace function public.update_product_search_vector()
returns trigger
language plpgsql
set search_path = 'public', 'extensions'
as $$
begin
  new.search_vector :=
    setweight(
      to_tsvector('portuguese', extensions.unaccent(coalesce(new.name, ''))),
      'A'
    ) ||
    setweight(
      to_tsvector('portuguese', extensions.unaccent(coalesce(new.model, ''))),
      'B'
    ) ||
    setweight(
      to_tsvector('portuguese', extensions.unaccent(coalesce(new.short_description, ''))),
      'C'
    );
  return new;
end;
$$;

create trigger products_update_search_vector
before insert or update of name, model, short_description
on public.products
for each row execute function public.update_product_search_vector();

create table public.product_category_links (
  product_id uuid not null references public.products(id) on delete cascade,
  category_id uuid not null references public.categories(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (product_id, category_id)
);

create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  sku_internal text unique,
  name text not null,
  attributes jsonb not null default '{}'::jsonb,
  gtin text,
  mpn text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint product_variants_attributes_object check (jsonb_typeof(attributes) = 'object')
);

create trigger product_variants_set_updated_at
before update on public.product_variants
for each row execute function public.set_updated_at();

create table public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete cascade,
  storage_path text,
  source_url text,
  source_name text,
  alt_text text not null,
  is_primary boolean not null default false,
  position integer not null default 0,
  width integer,
  height integer,
  mime_type text,
  file_size_bytes bigint,
  created_at timestamptz not null default now(),
  constraint product_images_has_source check (
    storage_path is not null or source_url is not null
  ),
  constraint product_images_dimensions_positive check (
    (width is null or width > 0) and (height is null or height > 0)
  ),
  constraint product_images_file_size_positive check (
    file_size_bytes is null or file_size_bytes >= 0
  )
);

create unique index product_images_one_primary_product_idx
on public.product_images(product_id)
where is_primary = true and variant_id is null;

create unique index product_images_one_primary_variant_idx
on public.product_images(variant_id)
where is_primary = true and variant_id is not null;

create table public.product_specifications (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete cascade,
  group_name text,
  specification_key text not null,
  specification_value text not null,
  unit text,
  position integer not null default 0,
  created_at timestamptz not null default now()
);

-- ============================================================
-- 6. LOJAS, AFILIADOS, OFERTAS E PRECOS
-- ============================================================
create table public.retailers (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  logo_url text,
  website_url text not null,
  reputation_note numeric(4,2),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint retailers_reputation_range check (
    reputation_note is null or reputation_note between 0 and 10
  )
);

create trigger retailers_set_updated_at
before update on public.retailers
for each row execute function public.set_updated_at();

create table public.affiliate_programs (
  id uuid primary key default gen_random_uuid(),
  retailer_id uuid not null references public.retailers(id) on delete cascade,
  name text not null,
  integration_type public.integration_type not null default 'manual',
  tracking_parameter text,
  commission_type text,
  credentials_reference text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint affiliate_programs_retailer_name_unique unique (retailer_id, name)
);

create trigger affiliate_programs_set_updated_at
before update on public.affiliate_programs
for each row execute function public.set_updated_at();

create table public.offers (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  product_variant_id uuid references public.product_variants(id) on delete cascade,
  retailer_id uuid not null references public.retailers(id) on delete restrict,
  affiliate_program_id uuid references public.affiliate_programs(id) on delete set null,
  external_product_id text,
  destination_url text not null,
  affiliate_url text,
  currency char(3) not null default 'BRL',
  current_price_cents bigint not null,
  previous_price_cents bigint,
  shipping_price_cents bigint,
  installment_count smallint,
  installment_price_cents bigint,
  availability public.availability_status not null default 'unknown',
  seller_name text,
  seller_reputation numeric(4,2),
  verified_at timestamptz,
  expires_at timestamptz,
  status public.offer_status not null default 'pending_verification',
  last_update_source public.integration_type not null default 'manual',
  created_by uuid references public.profiles(id) on delete set null,
  updated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint offers_current_price_nonnegative check (current_price_cents >= 0),
  constraint offers_previous_price_nonnegative check (
    previous_price_cents is null or previous_price_cents >= 0
  ),
  constraint offers_shipping_nonnegative check (
    shipping_price_cents is null or shipping_price_cents >= 0
  ),
  constraint offers_installments_valid check (
    (installment_count is null and installment_price_cents is null)
    or
    (installment_count > 0 and installment_price_cents >= 0)
  ),
  constraint offers_seller_reputation_range check (
    seller_reputation is null or seller_reputation between 0 and 10
  ),
  constraint offers_verified_when_active check (
    status <> 'active' or verified_at is not null
  )
);

create trigger offers_set_updated_at
before update on public.offers
for each row execute function public.set_updated_at();

create table public.offer_verifications (
  id uuid primary key default gen_random_uuid(),
  offer_id uuid not null references public.offers(id) on delete cascade,
  status_code integer,
  observed_price_cents bigint,
  observed_shipping_cents bigint,
  observed_availability public.availability_status,
  raw_response jsonb,
  error_message text,
  checked_at timestamptz not null default now(),
  source public.integration_type not null default 'manual',
  constraint offer_verifications_price_nonnegative check (
    observed_price_cents is null or observed_price_cents >= 0
  ),
  constraint offer_verifications_shipping_nonnegative check (
    observed_shipping_cents is null or observed_shipping_cents >= 0
  )
);

create table public.price_history (
  id bigint generated by default as identity primary key,
  offer_id uuid not null references public.offers(id) on delete cascade,
  price_cents bigint not null,
  shipping_price_cents bigint,
  availability public.availability_status not null default 'unknown',
  captured_at timestamptz not null default now(),
  source public.integration_type not null default 'manual',
  constraint price_history_price_nonnegative check (price_cents >= 0),
  constraint price_history_shipping_nonnegative check (
    shipping_price_cents is null or shipping_price_cents >= 0
  )
);

create unique index price_history_offer_captured_unique_idx
on public.price_history(offer_id, captured_at);

create or replace function public.capture_offer_price_history()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT'
     or new.current_price_cents is distinct from old.current_price_cents
     or new.shipping_price_cents is distinct from old.shipping_price_cents
     or new.availability is distinct from old.availability then
    insert into public.price_history (
      offer_id,
      price_cents,
      shipping_price_cents,
      availability,
      captured_at,
      source
    ) values (
      new.id,
      new.current_price_cents,
      new.shipping_price_cents,
      new.availability,
      coalesce(new.verified_at, now()),
      new.last_update_source
    )
    on conflict do nothing;
  end if;
  return new;
end;
$$;

create trigger offers_capture_price_history
after insert or update of current_price_cents, shipping_price_cents, availability
on public.offers
for each row execute function public.capture_offer_price_history();

-- Garante que uma variacao pertence ao mesmo produto do registro relacionado.
create or replace function public.validate_variant_product_match()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  variant_column text := tg_argv[0];
  variant_uuid uuid;
  expected_product_id uuid;
  actual_product_id uuid;
begin
  variant_uuid := nullif(to_jsonb(new) ->> variant_column, '')::uuid;
  expected_product_id := (to_jsonb(new) ->> 'product_id')::uuid;

  if variant_uuid is null then
    return new;
  end if;

  select pv.product_id
  into actual_product_id
  from public.product_variants pv
  where pv.id = variant_uuid;

  if actual_product_id is null then
    raise exception 'Variacao % nao encontrada.', variant_uuid;
  end if;

  if actual_product_id <> expected_product_id then
    raise exception 'A variacao % nao pertence ao produto %.', variant_uuid, expected_product_id;
  end if;

  return new;
end;
$$;

create trigger product_images_validate_variant
before insert or update of product_id, variant_id
on public.product_images
for each row execute function public.validate_variant_product_match('variant_id');

create trigger product_specifications_validate_variant
before insert or update of product_id, variant_id
on public.product_specifications
for each row execute function public.validate_variant_product_match('variant_id');

create trigger offers_validate_variant
before insert or update of product_id, product_variant_id
on public.offers
for each row execute function public.validate_variant_product_match('product_variant_id');

-- Garante que o programa de afiliados pertence a loja informada na oferta.
create or replace function public.validate_offer_affiliate_program()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  program_retailer_id uuid;
begin
  if new.affiliate_program_id is null then
    return new;
  end if;

  select ap.retailer_id
  into program_retailer_id
  from public.affiliate_programs ap
  where ap.id = new.affiliate_program_id;

  if program_retailer_id is null then
    raise exception 'Programa de afiliados % nao encontrado.', new.affiliate_program_id;
  end if;

  if program_retailer_id <> new.retailer_id then
    raise exception 'O programa de afiliados nao pertence a loja informada.';
  end if;

  return new;
end;
$$;

create trigger offers_validate_affiliate_program
before insert or update of retailer_id, affiliate_program_id
on public.offers
for each row execute function public.validate_offer_affiliate_program();

-- ============================================================
-- 7. TESTE DE FIBRA E CURADORIA
-- ============================================================
create table public.review_criteria (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  label text not null,
  description text,
  default_weight numeric(6,3) not null default 1,
  position integer not null default 0,
  active boolean not null default true,
  constraint review_criteria_weight_positive check (default_weight > 0)
);

create table public.category_review_weights (
  category_id uuid not null references public.categories(id) on delete cascade,
  criterion_id uuid not null references public.review_criteria(id) on delete cascade,
  weight numeric(6,3) not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (category_id, criterion_id),
  constraint category_review_weights_positive check (weight > 0)
);

create trigger category_review_weights_set_updated_at
before update on public.category_review_weights
for each row execute function public.set_updated_at();

create table public.editorial_reviews (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  author_id uuid references public.profiles(id) on delete set null,
  title text not null,
  summary text not null,
  verdict text not null,
  review_method text,
  overall_score numeric(4,2),
  status public.review_status not null default 'draft',
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint editorial_reviews_score_range check (
    overall_score is null or overall_score between 0 and 10
  ),
  constraint editorial_reviews_published_at_required check (
    status <> 'published' or published_at is not null
  )
);

create trigger editorial_reviews_set_updated_at
before update on public.editorial_reviews
for each row execute function public.set_updated_at();

create unique index editorial_reviews_one_published_per_product_idx
on public.editorial_reviews(product_id)
where status = 'published';

create table public.review_scores (
  review_id uuid not null references public.editorial_reviews(id) on delete cascade,
  criterion_id uuid not null references public.review_criteria(id) on delete restrict,
  score numeric(4,2) not null,
  explanation text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (review_id, criterion_id),
  constraint review_scores_range check (score between 0 and 10)
);

create trigger review_scores_set_updated_at
before update on public.review_scores
for each row execute function public.set_updated_at();

create or replace function public.recalculate_review_score(target_review_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  calculated_score numeric(4,2);
begin
  select round(
    sum(rs.score * coalesce(crw.weight, rc.default_weight))
    / nullif(sum(coalesce(crw.weight, rc.default_weight)), 0),
    2
  )
  into calculated_score
  from public.review_scores rs
  join public.review_criteria rc on rc.id = rs.criterion_id
  join public.editorial_reviews er on er.id = rs.review_id
  join public.products p on p.id = er.product_id
  left join public.category_review_weights crw
    on crw.category_id = p.primary_category_id
   and crw.criterion_id = rs.criterion_id
  where rs.review_id = target_review_id;

  update public.editorial_reviews
  set overall_score = calculated_score,
      updated_at = now()
  where id = target_review_id;
end;
$$;

create or replace function public.review_scores_recalculate_trigger()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  target_review_id uuid;
begin
  target_review_id := case
    when tg_op = 'DELETE' then old.review_id
    else new.review_id
  end;

  perform public.recalculate_review_score(target_review_id);

  if tg_op = 'DELETE' then
    return old;
  end if;

  return new;
end;
$$;

create trigger review_scores_recalculate
after insert or update or delete on public.review_scores
for each row execute function public.review_scores_recalculate_trigger();

-- ============================================================
-- 8. CONTEUDO EDITORIAL
-- ============================================================
create table public.content_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  description text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger content_categories_set_updated_at
before update on public.content_categories
for each row execute function public.set_updated_at();

create table public.content_posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid references public.profiles(id) on delete set null,
  type public.content_type not null,
  title text not null,
  slug text not null unique,
  excerpt text,
  body jsonb not null default '{}'::jsonb,
  cover_image_url text,
  status public.content_status not null default 'draft',
  published_at timestamptz,
  seo_title text,
  seo_description text,
  canonical_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint content_posts_body_object check (jsonb_typeof(body) = 'object'),
  constraint content_posts_published_at_required check (
    status <> 'published' or published_at is not null
  )
);

create trigger content_posts_set_updated_at
before update on public.content_posts
for each row execute function public.set_updated_at();

create table public.content_category_links (
  content_id uuid not null references public.content_posts(id) on delete cascade,
  category_id uuid not null references public.content_categories(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (content_id, category_id)
);

create table public.content_product_links (
  content_id uuid not null references public.content_posts(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  relation_type text not null default 'related',
  position integer not null default 0,
  created_at timestamptz not null default now(),
  primary key (content_id, product_id, relation_type)
);

-- ============================================================
-- 9. USUARIO, FAVORITOS, ALERTAS E CLUBE
-- ============================================================
create table public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint favorites_user_product_unique unique (user_id, product_id)
);

create table public.price_alerts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  target_price_cents bigint not null,
  channel public.notification_channel not null default 'email',
  status public.alert_status not null default 'active',
  last_notified_at timestamptz,
  last_notified_price_cents bigint,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint price_alerts_target_positive check (target_price_cents > 0),
  constraint price_alerts_last_price_nonnegative check (
    last_notified_price_cents is null or last_notified_price_cents >= 0
  ),
  constraint price_alerts_user_product_channel_unique unique (
    user_id, product_id, channel
  )
);

create trigger price_alerts_set_updated_at
before update on public.price_alerts
for each row execute function public.set_updated_at();

create table public.notification_preferences (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  price_alert_email boolean not null default true,
  weekly_digest_email boolean not null default true,
  black_bear_news_email boolean not null default true,
  marketing_email boolean not null default false,
  whatsapp_enabled boolean not null default false,
  updated_at timestamptz not null default now()
);

create trigger notification_preferences_set_updated_at
before update on public.notification_preferences
for each row execute function public.set_updated_at();

create table public.newsletter_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  name text not null,
  email text not null,
  phone text,
  email_consent boolean not null default false,
  whatsapp_consent boolean not null default false,
  interests text[] not null default '{}',
  source text,
  status text not null default 'pending',
  consented_at timestamptz,
  unsubscribed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint newsletter_email_normalized check (email = lower(trim(email))),
  constraint newsletter_consent_required check (
    email_consent = true or whatsapp_consent = true
  ),
  constraint newsletter_whatsapp_phone_required check (
    whatsapp_consent = false or nullif(trim(phone), '') is not null
  ),
  constraint newsletter_status_valid check (
    status in ('pending', 'active', 'unsubscribed', 'bounced', 'blocked')
  )
);

create unique index newsletter_subscriptions_active_email_unique_idx
on public.newsletter_subscriptions(email)
where status in ('pending', 'active');

create trigger newsletter_subscriptions_set_updated_at
before update on public.newsletter_subscriptions
for each row execute function public.set_updated_at();

create table public.recently_viewed (
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  viewed_at timestamptz not null default now(),
  primary key (user_id, product_id)
);

-- ============================================================
-- 10. ANALYTICS, FILAS, INTEGRACOES E AUDITORIA
-- ============================================================
create table public.click_events (
  id bigint generated by default as identity primary key,
  offer_id uuid not null references public.offers(id) on delete restrict,
  product_id uuid not null references public.products(id) on delete restrict,
  retailer_id uuid not null references public.retailers(id) on delete restrict,
  user_id uuid references public.profiles(id) on delete set null,
  session_hash text,
  source_page text,
  campaign text,
  device_type text,
  created_at timestamptz not null default now()
);

create table public.email_outbox (
  id uuid primary key default gen_random_uuid(),
  recipient text not null,
  template text not null,
  payload jsonb not null default '{}'::jsonb,
  status public.outbox_status not null default 'pending',
  attempts smallint not null default 0,
  scheduled_at timestamptz not null default now(),
  processing_started_at timestamptz,
  sent_at timestamptz,
  last_error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint email_outbox_payload_object check (jsonb_typeof(payload) = 'object'),
  constraint email_outbox_attempts_nonnegative check (attempts >= 0)
);

create trigger email_outbox_set_updated_at
before update on public.email_outbox
for each row execute function public.set_updated_at();

create table public.integration_runs (
  id uuid primary key default gen_random_uuid(),
  integration_name text not null,
  retailer_id uuid references public.retailers(id) on delete set null,
  status public.integration_run_status not null default 'running',
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  processed_count integer not null default 0,
  success_count integer not null default 0,
  failure_count integer not null default 0,
  metadata jsonb not null default '{}'::jsonb,
  error_summary text,
  constraint integration_runs_counts_nonnegative check (
    processed_count >= 0 and success_count >= 0 and failure_count >= 0
  ),
  constraint integration_runs_metadata_object check (jsonb_typeof(metadata) = 'object')
);

create table public.system_settings (
  key text primary key,
  value jsonb not null,
  description text,
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);

create table public.admin_audit_logs (
  id bigint generated by default as identity primary key,
  actor_user_id uuid references public.profiles(id) on delete set null,
  table_name text not null,
  record_id text,
  operation text not null,
  old_data jsonb,
  new_data jsonb,
  created_at timestamptz not null default now(),
  constraint admin_audit_logs_operation_valid check (
    operation in ('INSERT', 'UPDATE', 'DELETE')
  )
);

create or replace function public.audit_row_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  row_id text;
begin
  if tg_op = 'DELETE' then
    row_id := to_jsonb(old) ->> 'id';
  else
    row_id := to_jsonb(new) ->> 'id';
  end if;

  insert into public.admin_audit_logs (
    actor_user_id,
    table_name,
    record_id,
    operation,
    old_data,
    new_data
  ) values (
    (select auth.uid()),
    tg_table_name,
    row_id,
    tg_op,
    case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end,
    case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end
  );

  if tg_op = 'DELETE' then
    return old;
  end if;

  return new;
end;
$$;

create trigger audit_products
after insert or update or delete on public.products
for each row execute function public.audit_row_change();

create trigger audit_offers
after insert or update or delete on public.offers
for each row execute function public.audit_row_change();

create trigger audit_editorial_reviews
after insert or update or delete on public.editorial_reviews
for each row execute function public.audit_row_change();

create trigger audit_content_posts
after insert or update or delete on public.content_posts
for each row execute function public.audit_row_change();

-- ============================================================
-- 11. INDICES
-- ============================================================
create index categories_parent_position_idx
on public.categories(parent_id, position)
where active = true;

create index products_status_category_idx
on public.products(status, primary_category_id);

create index products_brand_idx
on public.products(brand_id);

create index products_featured_idx
on public.products(featured, published_at desc)
where status = 'published';

create index products_search_vector_idx
on public.products using gin(search_vector);

create index products_name_trgm_idx
on public.products using gin(name extensions.gin_trgm_ops);

create index product_category_links_category_idx
on public.product_category_links(category_id, product_id);

create index product_variants_product_idx
on public.product_variants(product_id, active);

create index product_images_product_position_idx
on public.product_images(product_id, position);

create index product_specifications_product_position_idx
on public.product_specifications(product_id, position);

create index affiliate_programs_retailer_active_idx
on public.affiliate_programs(retailer_id, active);

create index offers_product_status_price_idx
on public.offers(product_id, status, current_price_cents);

create index offers_variant_status_price_idx
on public.offers(product_variant_id, status, current_price_cents)
where product_variant_id is not null;

create index offers_retailer_status_idx
on public.offers(retailer_id, status);

create index offers_verified_at_idx
on public.offers(verified_at desc)
where status = 'active';

create index offers_expires_at_idx
on public.offers(expires_at)
where status = 'active' and expires_at is not null;

create index offer_verifications_offer_checked_idx
on public.offer_verifications(offer_id, checked_at desc);

create index price_history_offer_captured_idx
on public.price_history(offer_id, captured_at desc);

create index editorial_reviews_product_status_idx
on public.editorial_reviews(product_id, status);

create index content_posts_type_status_published_idx
on public.content_posts(type, status, published_at desc);

create index content_product_links_product_idx
on public.content_product_links(product_id, position);

create index favorites_user_created_idx
on public.favorites(user_id, created_at desc);

create index price_alerts_active_product_idx
on public.price_alerts(product_id, target_price_cents)
where status = 'active';

create index recently_viewed_user_viewed_idx
on public.recently_viewed(user_id, viewed_at desc);

create index click_events_offer_created_idx
on public.click_events(offer_id, created_at desc);

create index click_events_product_created_idx
on public.click_events(product_id, created_at desc);

create index email_outbox_pending_idx
on public.email_outbox(status, scheduled_at)
where status in ('pending', 'failed');

create index integration_runs_name_started_idx
on public.integration_runs(integration_name, started_at desc);

create index admin_audit_logs_table_record_idx
on public.admin_audit_logs(table_name, record_id, created_at desc);

-- ============================================================
-- 12. VIEWS PUBLICAS
-- As views usam as permissoes do usuario que consulta e respeitam RLS.
-- ============================================================
create view public.current_best_offers_view
with (security_invoker = true)
as
with ranked as (
  select
    o.*,
    coalesce(o.shipping_price_cents, 0) as normalized_shipping_cents,
    o.current_price_cents + coalesce(o.shipping_price_cents, 0) as total_price_cents,
    row_number() over (
      partition by o.product_id
      order by
        o.current_price_cents + coalesce(o.shipping_price_cents, 0) asc,
        o.verified_at desc nulls last
    ) as ranking
  from public.offers o
  where o.status = 'active'
    and o.availability = 'in_stock'
    and (o.expires_at is null or o.expires_at > now())
)
select
  id as offer_id,
  product_id,
  product_variant_id,
  retailer_id,
  current_price_cents,
  previous_price_cents,
  shipping_price_cents,
  total_price_cents,
  currency,
  verified_at,
  case
    when previous_price_cents is not null
     and previous_price_cents > current_price_cents
    then round(
      ((previous_price_cents - current_price_cents)::numeric
       / previous_price_cents::numeric) * 100,
      2
    )
    else null
  end as discount_percentage
from ranked
where ranking = 1;

create view public.product_cards_view
with (security_invoker = true)
as
select
  p.id as product_id,
  p.name,
  p.slug,
  p.model,
  p.short_description,
  p.primary_category_id,
  c.name as category_name,
  c.slug as category_slug,
  p.brand_id,
  b.name as brand_name,
  img.image_url,
  er.overall_score as fiber_score,
  best.offer_id,
  best.retailer_id,
  r.name as retailer_name,
  best.current_price_cents,
  best.previous_price_cents,
  best.shipping_price_cents,
  best.total_price_cents,
  best.discount_percentage,
  best.currency,
  best.verified_at
from public.products p
left join public.categories c on c.id = p.primary_category_id
left join public.brands b on b.id = p.brand_id
left join lateral (
  select coalesce(pi.storage_path, pi.source_url) as image_url
  from public.product_images pi
  where pi.product_id = p.id
  order by pi.is_primary desc, pi.position asc
  limit 1
) img on true
left join public.editorial_reviews er
  on er.product_id = p.id
 and er.status = 'published'
left join public.current_best_offers_view best
  on best.product_id = p.id
left join public.retailers r
  on r.id = best.retailer_id
where p.status = 'published';

create or replace function public.search_products(
  search_query text,
  result_limit integer default 20
)
returns table (
  product_id uuid,
  name text,
  slug text,
  brand_name text,
  category_name text,
  fiber_score numeric,
  current_price_cents bigint,
  image_url text,
  rank_score real
)
language sql
stable
set search_path = 'public', 'extensions'
as $$
  select
    pc.product_id,
    pc.name,
    pc.slug,
    pc.brand_name,
    pc.category_name,
    pc.fiber_score,
    pc.current_price_cents,
    pc.image_url,
    greatest(
      ts_rank(
        p.search_vector,
        websearch_to_tsquery('portuguese', extensions.unaccent(search_query))
      ),
      extensions.similarity(extensions.unaccent(p.name), extensions.unaccent(search_query))
    )::real as rank_score
  from public.products p
  join public.product_cards_view pc on pc.product_id = p.id
  where p.search_vector @@ websearch_to_tsquery(
          'portuguese',
          extensions.unaccent(search_query)
        )
     or extensions.similarity(
          extensions.unaccent(p.name),
          extensions.unaccent(search_query)
        ) >= 0.20
  order by rank_score desc, pc.fiber_score desc nulls last
  limit least(greatest(result_limit, 1), 100);
$$;

-- ============================================================
-- 13. ROW LEVEL SECURITY
-- ============================================================
alter table public.profiles enable row level security;
alter table public.brands enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_category_links enable row level security;
alter table public.product_variants enable row level security;
alter table public.product_images enable row level security;
alter table public.product_specifications enable row level security;
alter table public.retailers enable row level security;
alter table public.affiliate_programs enable row level security;
alter table public.offers enable row level security;
alter table public.offer_verifications enable row level security;
alter table public.price_history enable row level security;
alter table public.review_criteria enable row level security;
alter table public.category_review_weights enable row level security;
alter table public.editorial_reviews enable row level security;
alter table public.review_scores enable row level security;
alter table public.content_categories enable row level security;
alter table public.content_posts enable row level security;
alter table public.content_category_links enable row level security;
alter table public.content_product_links enable row level security;
alter table public.favorites enable row level security;
alter table public.price_alerts enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.newsletter_subscriptions enable row level security;
alter table public.recently_viewed enable row level security;
alter table public.click_events enable row level security;
alter table public.email_outbox enable row level security;
alter table public.integration_runs enable row level security;
alter table public.system_settings enable row level security;
alter table public.admin_audit_logs enable row level security;

-- Perfil: o usuario acessa o proprio perfil; perfis editoriais ficam publicos.
create policy profiles_select_own_or_staff_public
on public.profiles for select
using (
  id = (select auth.uid())
  or role in ('editor', 'admin', 'super_admin')
);

create policy profiles_update_own
on public.profiles for update
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

create policy profiles_admin_manage
on public.profiles for all
using (public.is_admin())
with check (public.is_admin());

-- Conteudo publico.
create policy brands_public_read
on public.brands for select
using (active = true);

create policy categories_public_read
on public.categories for select
using (active = true);

create policy products_public_read
on public.products for select
using (status = 'published');

create policy product_category_links_public_read
on public.product_category_links for select
using (
  exists (
    select 1 from public.products p
    where p.id = product_id and p.status = 'published'
  )
);

create policy product_variants_public_read
on public.product_variants for select
using (
  active = true
  and exists (
    select 1 from public.products p
    where p.id = product_id and p.status = 'published'
  )
);

create policy product_images_public_read
on public.product_images for select
using (
  exists (
    select 1 from public.products p
    where p.id = product_id and p.status = 'published'
  )
);

create policy product_specifications_public_read
on public.product_specifications for select
using (
  exists (
    select 1 from public.products p
    where p.id = product_id and p.status = 'published'
  )
);

create policy retailers_public_read
on public.retailers for select
using (active = true);

create policy affiliate_programs_staff_read
on public.affiliate_programs for select
using (public.is_staff());

create policy offers_public_read
on public.offers for select
using (
  status = 'active'
  and exists (
    select 1 from public.products p
    where p.id = product_id and p.status = 'published'
  )
  and exists (
    select 1 from public.retailers r
    where r.id = retailer_id and r.active = true
  )
);

create policy offer_verifications_staff_read
on public.offer_verifications for select
using (public.is_staff());

create policy price_history_public_read
on public.price_history for select
using (
  exists (
    select 1
    from public.offers o
    join public.products p on p.id = o.product_id
    join public.retailers r on r.id = o.retailer_id
    where o.id = offer_id
      and p.status = 'published'
      and r.active = true
  )
);

create policy review_criteria_public_read
on public.review_criteria for select
using (active = true);

create policy category_review_weights_public_read
on public.category_review_weights for select
using (true);

create policy editorial_reviews_public_read
on public.editorial_reviews for select
using (
  status = 'published'
  and exists (
    select 1 from public.products p
    where p.id = product_id and p.status = 'published'
  )
);

create policy review_scores_public_read
on public.review_scores for select
using (
  exists (
    select 1 from public.editorial_reviews er
    where er.id = review_id and er.status = 'published'
  )
);

create policy content_categories_public_read
on public.content_categories for select
using (active = true);

create policy content_posts_public_read
on public.content_posts for select
using (status = 'published');

create policy content_category_links_public_read
on public.content_category_links for select
using (
  exists (
    select 1 from public.content_posts cp
    where cp.id = content_id and cp.status = 'published'
  )
);

create policy content_product_links_public_read
on public.content_product_links for select
using (
  exists (
    select 1 from public.content_posts cp
    where cp.id = content_id and cp.status = 'published'
  )
);

-- Dados privados do usuario.
create policy favorites_own_all
on public.favorites for all
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy price_alerts_own_all
on public.price_alerts for all
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy notification_preferences_own_all
on public.notification_preferences for all
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy newsletter_subscriptions_own_read
on public.newsletter_subscriptions for select
using (user_id = (select auth.uid()));

create policy newsletter_subscriptions_own_update
on public.newsletter_subscriptions for update
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy recently_viewed_own_all
on public.recently_viewed for all
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

-- Tabelas operacionais: somente equipe autorizada.
create policy click_events_staff_read
on public.click_events for select
using (public.is_staff());

create policy email_outbox_staff_read
on public.email_outbox for select
using (public.is_staff());

create policy integration_runs_staff_read
on public.integration_runs for select
using (public.is_staff());

create policy system_settings_admin_manage
on public.system_settings for all
using (public.is_admin())
with check (public.is_admin());

create policy admin_audit_logs_admin_read
on public.admin_audit_logs for select
using (public.is_admin());

-- Politica administrativa reutilizada nas tabelas editoriais/comerciais.
do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'brands',
    'categories',
    'products',
    'product_category_links',
    'product_variants',
    'product_images',
    'product_specifications',
    'retailers',
    'affiliate_programs',
    'offers',
    'offer_verifications',
    'price_history',
    'review_criteria',
    'category_review_weights',
    'editorial_reviews',
    'review_scores',
    'content_categories',
    'content_posts',
    'content_category_links',
    'content_product_links'
  ]
  loop
    execute format(
      'create policy %I_staff_manage on public.%I for all using (public.is_staff()) with check (public.is_staff())',
      table_name,
      table_name
    );
  end loop;
end;
$$;

-- ============================================================
-- 14. PRIVILEGIOS
-- ============================================================
revoke all on all tables in schema public from anon, authenticated;
revoke all on all functions in schema public from anon, authenticated;

-- Leitura publica do catalogo e conteudo.
grant select on public.profiles to anon, authenticated;
grant select on public.brands to anon, authenticated;
grant select on public.categories to anon, authenticated;
grant select on public.products to anon, authenticated;
grant select on public.product_category_links to anon, authenticated;
grant select on public.product_variants to anon, authenticated;
grant select on public.product_images to anon, authenticated;
grant select on public.product_specifications to anon, authenticated;
grant select on public.retailers to anon, authenticated;
grant select on public.offers to anon, authenticated;
grant select on public.price_history to anon, authenticated;
grant select on public.review_criteria to anon, authenticated;
grant select on public.category_review_weights to anon, authenticated;
grant select on public.editorial_reviews to anon, authenticated;
grant select on public.review_scores to anon, authenticated;
grant select on public.content_categories to anon, authenticated;
grant select on public.content_posts to anon, authenticated;
grant select on public.content_category_links to anon, authenticated;
grant select on public.content_product_links to anon, authenticated;
grant select on public.current_best_offers_view to anon, authenticated;
grant select on public.product_cards_view to anon, authenticated;
grant execute on function public.search_products(text, integer) to anon, authenticated;

-- Usuario autenticado.
grant update (display_name, avatar_url) on public.profiles to authenticated;
grant select, insert, update, delete on public.favorites to authenticated;
grant select, insert, update, delete on public.price_alerts to authenticated;
grant select, insert, update, delete on public.notification_preferences to authenticated;
grant select, update on public.newsletter_subscriptions to authenticated;
grant select, insert, update, delete on public.recently_viewed to authenticated;

-- Sequencias de identity usadas por operacoes via servidor/equipe.
grant usage, select on all sequences in schema public to authenticated;

-- Funcoes de autorizacao podem ser chamadas pelas politicas.
grant execute on function public.has_any_role(public.app_role[]) to anon, authenticated;
grant execute on function public.is_staff() to anon, authenticated;
grant execute on function public.is_admin() to anon, authenticated;

-- A equipe recebe acesso por RLS; as permissoes SQL abaixo habilitam as operacoes.
grant select, insert, update, delete on all tables in schema public to authenticated;

-- Protege campos de privilegio do perfil contra alteracao direta pelo usuario.
revoke update (role, status, created_at, updated_at) on public.profiles from authenticated;
grant update (display_name, avatar_url) on public.profiles to authenticated;

commit;
