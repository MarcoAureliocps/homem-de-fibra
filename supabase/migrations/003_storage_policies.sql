-- Homem de Fibra
-- Migration 003: buckets e politicas do Supabase Storage
-- Execute depois de 001_schema.sql e 002_seed_mvp.sql.
--
-- Convencoes de caminho:
--   products/<product_uuid>/<arquivo>
--   brands/<brand_uuid>/<arquivo>
--   categories/<category_uuid>/<arquivo>
--   content/<content_uuid>/<arquivo>
--   black-bear/<collection-or-product>/<arquivo>
--   avatars/<auth_user_uuid>/<arquivo>
--   temporary/<auth_user_uuid-or-job>/<arquivo>

begin;

-- ============================================================
-- 1. BUCKETS
-- ============================================================
insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values
  (
    'products',
    'products',
    true,
    8388608,
    array['image/jpeg', 'image/png', 'image/webp', 'image/avif']
  ),
  (
    'brands',
    'brands',
    true,
    4194304,
    array['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml']
  ),
  (
    'categories',
    'categories',
    true,
    6291456,
    array['image/jpeg', 'image/png', 'image/webp', 'image/avif', 'image/svg+xml']
  ),
  (
    'content',
    'content',
    true,
    10485760,
    array['image/jpeg', 'image/png', 'image/webp', 'image/avif']
  ),
  (
    'black-bear',
    'black-bear',
    true,
    10485760,
    array['image/jpeg', 'image/png', 'image/webp', 'image/avif']
  ),
  (
    'avatars',
    'avatars',
    true,
    2097152,
    array['image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'temporary',
    'temporary',
    false,
    20971520,
    array[
      'image/jpeg',
      'image/png',
      'image/webp',
      'image/avif',
      'text/csv',
      'application/pdf'
    ]
  )
on conflict (id) do update
set name = excluded.name,
    public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

-- ============================================================
-- 2. REMOVE POLITICAS ANTIGAS DESTA MIGRATION
-- ============================================================
drop policy if exists hdf_public_media_read on storage.objects;
drop policy if exists hdf_staff_public_media_insert on storage.objects;
drop policy if exists hdf_staff_public_media_update on storage.objects;
drop policy if exists hdf_staff_public_media_delete on storage.objects;
drop policy if exists hdf_avatars_read on storage.objects;
drop policy if exists hdf_avatars_insert_own_folder on storage.objects;
drop policy if exists hdf_avatars_update_own_folder on storage.objects;
drop policy if exists hdf_avatars_delete_own_folder on storage.objects;
drop policy if exists hdf_staff_temporary_read on storage.objects;
drop policy if exists hdf_staff_temporary_insert on storage.objects;
drop policy if exists hdf_staff_temporary_update on storage.objects;
drop policy if exists hdf_staff_temporary_delete on storage.objects;

-- ============================================================
-- 3. MIDIA PUBLICA DO CATALOGO E EDITORIAL
-- ============================================================
create policy hdf_public_media_read
on storage.objects
for select
to public
using (
  bucket_id in ('products', 'brands', 'categories', 'content', 'black-bear')
);

create policy hdf_staff_public_media_insert
on storage.objects
for insert
to authenticated
with check (
  bucket_id in ('products', 'brands', 'categories', 'content', 'black-bear')
  and public.is_staff()
);

create policy hdf_staff_public_media_update
on storage.objects
for update
to authenticated
using (
  bucket_id in ('products', 'brands', 'categories', 'content', 'black-bear')
  and public.is_staff()
)
with check (
  bucket_id in ('products', 'brands', 'categories', 'content', 'black-bear')
  and public.is_staff()
);

create policy hdf_staff_public_media_delete
on storage.objects
for delete
to authenticated
using (
  bucket_id in ('products', 'brands', 'categories', 'content', 'black-bear')
  and public.is_staff()
);

-- ============================================================
-- 4. AVATARES
-- O primeiro segmento precisa ser o UUID do usuario autenticado.
-- Exemplo: avatars/550e8400-e29b-41d4-a716-446655440000/avatar.webp
-- ============================================================
create policy hdf_avatars_read
on storage.objects
for select
to public
using (bucket_id = 'avatars');

create policy hdf_avatars_insert_own_folder
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy hdf_avatars_update_own_folder
on storage.objects
for update
to authenticated
using (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = (select auth.uid())::text
)
with check (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy hdf_avatars_delete_own_folder
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- ============================================================
-- 5. ARQUIVOS TEMPORARIOS PRIVADOS
-- Somente equipe. O service role continua podendo operar via servidor.
-- ============================================================
create policy hdf_staff_temporary_read
on storage.objects
for select
to authenticated
using (
  bucket_id = 'temporary'
  and public.is_staff()
);

create policy hdf_staff_temporary_insert
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'temporary'
  and public.is_staff()
);

create policy hdf_staff_temporary_update
on storage.objects
for update
to authenticated
using (
  bucket_id = 'temporary'
  and public.is_staff()
)
with check (
  bucket_id = 'temporary'
  and public.is_staff()
);

create policy hdf_staff_temporary_delete
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'temporary'
  and public.is_staff()
);

commit;
