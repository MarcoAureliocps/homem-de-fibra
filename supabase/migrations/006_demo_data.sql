-- Homem de Fibra
-- Migration 006: dados ficticios para prototipo e homologacao
-- Execute depois de 005_admin_rpc.sql.
--
-- IMPORTANTE:
--   - Os precos, links, avaliacoes e textos abaixo sao demonstrativos.
--   - Nao execute este arquivo em producao sem revisar ou remover os dados.
--   - Os links usam example.com e nao representam programas de afiliados reais.

begin;

-- ============================================================
-- 1. MARCAS ADICIONAIS
-- ============================================================
insert into public.brands (name, slug, description, active)
values
  ('Bosch', 'bosch', 'Marca demonstrativa para ferramentas eletricas.', true),
  ('Vonder', 'vonder', 'Marca demonstrativa para ferramentas e equipamentos.', true),
  ('Tramontina', 'tramontina', 'Marca demonstrativa para utensilios e facas culinarias.', true),
  ('Wahl', 'wahl', 'Marca demonstrativa para maquinas e aparadores.', true),
  ('Legado Couro', 'legado-couro', 'Marca ficticia de artigos masculinos em couro.', true)
on conflict (slug) do update
set description = excluded.description,
    active = true;

insert into public.retailers (name, slug, website_url, active)
values ('Loja Black Bear', 'loja-black-bear', 'https://example.com/black-bear', true)
on conflict (slug) do update
set website_url = excluded.website_url,
    active = true;

insert into public.affiliate_programs (retailer_id, name, integration_type, active)
select r.id, 'Loja Black Bear - Cadastro manual', 'manual', true
from public.retailers r
where r.slug = 'loja-black-bear'
on conflict (retailer_id, name) do nothing;

-- ============================================================
-- 2. PRODUTOS PUBLICADOS
-- ============================================================
insert into public.products (
  brand_id, primary_category_id, name, slug, model,
  short_description, full_description, verdict,
  recommended_for, not_recommended_for,
  status, featured, published_at
)
select
  b.id,
  c.id,
  'Parafusadeira Bosch GSR 120-LI',
  'parafusadeira-bosch-gsr-120-li',
  'GSR 120-LI',
  'Parafusadeira compacta para montagem, manutencao e reparos frequentes.',
  'Produto demonstrativo usado para validar catalogo, comparacao de lojas, historico de precos e Teste de Fibra.',
  'Boa escolha para uso domestico e manutencao frequente, com equilibrio entre construcao, autonomia e preco.',
  array['Montagem de moveis', 'Pequenos reparos', 'Manutencao residencial'],
  array['Uso industrial continuo', 'Perfuracao pesada em concreto'],
  'published',
  true,
  '2026-07-01 09:00:00-03'::timestamptz
from public.brands b
join public.categories c on c.slug = 'ferramentas-eletricas'
where b.slug = 'bosch'
on conflict (slug) do update
set brand_id = excluded.brand_id,
    primary_category_id = excluded.primary_category_id,
    name = excluded.name,
    model = excluded.model,
    short_description = excluded.short_description,
    full_description = excluded.full_description,
    verdict = excluded.verdict,
    recommended_for = excluded.recommended_for,
    not_recommended_for = excluded.not_recommended_for,
    status = excluded.status,
    featured = excluded.featured,
    published_at = excluded.published_at;

insert into public.products (
  brand_id, primary_category_id, name, slug, model,
  short_description, full_description, verdict,
  recommended_for, not_recommended_for,
  status, featured, published_at
)
select
  b.id,
  c.id,
  'Compressor Portatil Vonder CPV 12',
  'compressor-portatil-vonder-cpv-12',
  'CPV 12',
  'Compressor automotivo compacto para calibragem e situacoes de emergencia.',
  'Produto demonstrativo para a categoria Garagem, com dados ficticios de oferta e avaliacao.',
  'Equipamento util para manter no porta-malas, principalmente em viagens e emergencias leves.',
  array['Calibragem emergencial', 'Viagens', 'Kit automotivo'],
  array['Uso profissional continuo', 'Ferramentas pneumaticas'],
  'published',
  true,
  '2026-07-01 09:10:00-03'::timestamptz
from public.brands b
join public.categories c on c.slug = 'emergencia-automotiva'
where b.slug = 'vonder'
on conflict (slug) do update
set brand_id = excluded.brand_id,
    primary_category_id = excluded.primary_category_id,
    name = excluded.name,
    model = excluded.model,
    short_description = excluded.short_description,
    full_description = excluded.full_description,
    verdict = excluded.verdict,
    recommended_for = excluded.recommended_for,
    not_recommended_for = excluded.not_recommended_for,
    status = excluded.status,
    featured = excluded.featured,
    published_at = excluded.published_at;

insert into public.products (
  brand_id, primary_category_id, name, slug, model,
  short_description, full_description, verdict,
  recommended_for, not_recommended_for,
  status, featured, published_at
)
select
  b.id,
  c.id,
  'Faca Tramontina Century 8 polegadas',
  'faca-tramontina-century-8',
  'Century 8',
  'Faca culinaria para preparo de carnes, legumes e uso geral na cozinha.',
  'Produto demonstrativo da area Churrasco e Cozinha, sem intencao de representar preco real atual.',
  'Uma opcao equilibrada para quem busca uma faca principal versatil e de manutencao simples.',
  array['Churrasco', 'Cozinha domestica', 'Preparo de carnes'],
  array['Uso sem afiacao periodica', 'Lavagem descuidada em maquina'],
  'published',
  true,
  '2026-07-01 09:20:00-03'::timestamptz
from public.brands b
join public.categories c on c.slug = 'facas-culinarias'
where b.slug = 'tramontina'
on conflict (slug) do update
set brand_id = excluded.brand_id,
    primary_category_id = excluded.primary_category_id,
    name = excluded.name,
    model = excluded.model,
    short_description = excluded.short_description,
    full_description = excluded.full_description,
    verdict = excluded.verdict,
    recommended_for = excluded.recommended_for,
    not_recommended_for = excluded.not_recommended_for,
    status = excluded.status,
    featured = excluded.featured,
    published_at = excluded.published_at;

insert into public.products (
  brand_id, primary_category_id, name, slug, model,
  short_description, full_description, verdict,
  recommended_for, not_recommended_for,
  status, featured, published_at
)
select
  b.id,
  c.id,
  'Carteira Legado Couro Compacta',
  'carteira-legado-couro-compacta',
  'LC-01',
  'Carteira ficticia de couro com construcao compacta e visual atemporal.',
  'Produto ficticio criado exclusivamente para demonstrar a categoria Estilo e seus filtros.',
  'Boa proposta para quem prefere levar poucos cartoes e quer um acessorio discreto.',
  array['Uso diario', 'Presente', 'Estilo minimalista'],
  array['Quem carrega muitos documentos', 'Quem precisa de porta-moedas'],
  'published',
  false,
  '2026-07-01 09:30:00-03'::timestamptz
from public.brands b
join public.categories c on c.slug = 'carteiras-e-cintos'
where b.slug = 'legado-couro'
on conflict (slug) do update
set brand_id = excluded.brand_id,
    primary_category_id = excluded.primary_category_id,
    name = excluded.name,
    model = excluded.model,
    short_description = excluded.short_description,
    full_description = excluded.full_description,
    verdict = excluded.verdict,
    recommended_for = excluded.recommended_for,
    not_recommended_for = excluded.not_recommended_for,
    status = excluded.status,
    featured = excluded.featured,
    published_at = excluded.published_at;

insert into public.products (
  brand_id, primary_category_id, name, slug, model,
  short_description, full_description, verdict,
  recommended_for, not_recommended_for,
  status, featured, published_at
)
select
  b.id,
  c.id,
  'Aparador Wahl Aqua Blade',
  'aparador-wahl-aqua-blade',
  'Aqua Blade',
  'Aparador demonstrativo para barba, cabelo e acabamento de uso pessoal.',
  'Cadastro de homologacao para testar atributos, comparativos, ofertas e conteudo editorial.',
  'Produto versatil para cuidado pessoal, principalmente para quem prefere manter barba curta e acabamento frequente.',
  array['Barba curta', 'Acabamento', 'Uso pessoal'],
  array['Barbear totalmente rente', 'Uso intensivo em barbearia'],
  'published',
  false,
  '2026-07-01 09:40:00-03'::timestamptz
from public.brands b
join public.categories c on c.slug = 'maquinas-e-aparadores'
where b.slug = 'wahl'
on conflict (slug) do update
set brand_id = excluded.brand_id,
    primary_category_id = excluded.primary_category_id,
    name = excluded.name,
    model = excluded.model,
    short_description = excluded.short_description,
    full_description = excluded.full_description,
    verdict = excluded.verdict,
    recommended_for = excluded.recommended_for,
    not_recommended_for = excluded.not_recommended_for,
    status = excluded.status,
    featured = excluded.featured,
    published_at = excluded.published_at;

insert into public.products (
  brand_id, primary_category_id, name, slug, model,
  short_description, full_description, verdict,
  recommended_for, not_recommended_for,
  status, featured, published_at
)
select
  b.id,
  c.id,
  'Camiseta Black Bear Masters Fibra Antiga',
  'camiseta-black-bear-masters-fibra-antiga',
  'BB-MASTERS-01',
  'Camiseta ficticia da linha Masters, inspirada na disciplina old school do jiu-jitsu.',
  'Produto demonstrativo da marca propria Black Bear para validar variacoes, imagens e integracao com o ecossistema Homem de Fibra.',
  'Peca conceitual para praticantes masters que valorizam historia, constancia e identidade dentro e fora do tatame.',
  array['Jiu-jitsu masters', 'Uso casual', 'Presente para praticante'],
  array['Quem procura uniforme de competicao', 'Treino como rashguard'],
  'published',
  true,
  '2026-07-01 09:50:00-03'::timestamptz
from public.brands b
join public.categories c on c.slug = 'jiu-jitsu'
where b.slug = 'black-bear'
on conflict (slug) do update
set brand_id = excluded.brand_id,
    primary_category_id = excluded.primary_category_id,
    name = excluded.name,
    model = excluded.model,
    short_description = excluded.short_description,
    full_description = excluded.full_description,
    verdict = excluded.verdict,
    recommended_for = excluded.recommended_for,
    not_recommended_for = excluded.not_recommended_for,
    status = excluded.status,
    featured = excluded.featured,
    published_at = excluded.published_at;

-- Categorias principais e secundarias.
insert into public.product_category_links (product_id, category_id)
select p.id, c.id
from (values
  ('parafusadeira-bosch-gsr-120-li', 'oficina'),
  ('parafusadeira-bosch-gsr-120-li', 'ferramentas-eletricas'),
  ('compressor-portatil-vonder-cpv-12', 'garagem'),
  ('compressor-portatil-vonder-cpv-12', 'emergencia-automotiva'),
  ('faca-tramontina-century-8', 'churrasco'),
  ('faca-tramontina-century-8', 'facas-culinarias'),
  ('carteira-legado-couro-compacta', 'estilo'),
  ('carteira-legado-couro-compacta', 'carteiras-e-cintos'),
  ('aparador-wahl-aqua-blade', 'barbearia'),
  ('aparador-wahl-aqua-blade', 'maquinas-e-aparadores'),
  ('camiseta-black-bear-masters-fibra-antiga', 'forca-e-disciplina'),
  ('camiseta-black-bear-masters-fibra-antiga', 'jiu-jitsu'),
  ('camiseta-black-bear-masters-fibra-antiga', 'camisetas')
) as links(product_slug, category_slug)
join public.products p on p.slug = links.product_slug
join public.categories c on c.slug = links.category_slug
on conflict do nothing;

-- ============================================================
-- 3. VARIACOES BLACK BEAR
-- ============================================================
insert into public.product_variants (
  id, product_id, sku_internal, name, attributes, active
)
select
  variant.id,
  p.id,
  variant.sku,
  variant.name,
  variant.attributes,
  true
from public.products p
cross join (values
  ('71000000-0000-4000-8000-000000000001'::uuid, 'BB-MASTERS-01-M', 'Tamanho M', '{"size":"M","color":"Preto"}'::jsonb),
  ('71000000-0000-4000-8000-000000000002'::uuid, 'BB-MASTERS-01-G', 'Tamanho G', '{"size":"G","color":"Preto"}'::jsonb),
  ('71000000-0000-4000-8000-000000000003'::uuid, 'BB-MASTERS-01-GG', 'Tamanho GG', '{"size":"GG","color":"Preto"}'::jsonb)
) as variant(id, sku, name, attributes)
where p.slug = 'camiseta-black-bear-masters-fibra-antiga'
on conflict (id) do update
set product_id = excluded.product_id,
    sku_internal = excluded.sku_internal,
    name = excluded.name,
    attributes = excluded.attributes,
    active = true;

-- ============================================================
-- 4. IMAGENS PLACEHOLDER
-- ============================================================
insert into public.product_images (
  id, product_id, source_url, source_name, alt_text, is_primary, position,
  width, height, mime_type
)
select
  image_data.id,
  p.id,
  image_data.url,
  'Placeholder demonstrativo',
  image_data.alt_text,
  true,
  0,
  800,
  800,
  'image/png'
from (values
  ('31000000-0000-4000-8000-000000000001'::uuid, 'parafusadeira-bosch-gsr-120-li', 'https://placehold.co/800x800/F3F0E9/17191C.png?text=Bosch+GSR+120-LI', 'Parafusadeira Bosch GSR 120-LI em fundo claro'),
  ('31000000-0000-4000-8000-000000000002'::uuid, 'compressor-portatil-vonder-cpv-12', 'https://placehold.co/800x800/F3F0E9/17191C.png?text=Compressor+Vonder', 'Compressor portatil Vonder em fundo claro'),
  ('31000000-0000-4000-8000-000000000003'::uuid, 'faca-tramontina-century-8', 'https://placehold.co/800x800/F3F0E9/17191C.png?text=Faca+Century+8', 'Faca culinaria Tramontina Century em fundo claro'),
  ('31000000-0000-4000-8000-000000000004'::uuid, 'carteira-legado-couro-compacta', 'https://placehold.co/800x800/F3F0E9/17191C.png?text=Carteira+Legado', 'Carteira compacta de couro em fundo claro'),
  ('31000000-0000-4000-8000-000000000005'::uuid, 'aparador-wahl-aqua-blade', 'https://placehold.co/800x800/F3F0E9/17191C.png?text=Wahl+Aqua+Blade', 'Aparador Wahl Aqua Blade em fundo claro'),
  ('31000000-0000-4000-8000-000000000006'::uuid, 'camiseta-black-bear-masters-fibra-antiga', 'https://placehold.co/800x800/17191C/F3F0E9.png?text=Black+Bear+Masters', 'Camiseta Black Bear Masters Fibra Antiga')
) as image_data(id, product_slug, url, alt_text)
join public.products p on p.slug = image_data.product_slug
on conflict (id) do update
set product_id = excluded.product_id,
    source_url = excluded.source_url,
    source_name = excluded.source_name,
    alt_text = excluded.alt_text,
    is_primary = excluded.is_primary,
    position = excluded.position,
    width = excluded.width,
    height = excluded.height,
    mime_type = excluded.mime_type;

-- ============================================================
-- 5. ESPECIFICACOES
-- ============================================================
insert into public.product_specifications (
  id, product_id, group_name, specification_key, specification_value, unit, position
)
select spec.id, p.id, spec.group_name, spec.key, spec.value, spec.unit, spec.position
from (values
  ('32000000-0000-4000-8000-000000000001'::uuid, 'parafusadeira-bosch-gsr-120-li', 'Energia', 'Tensao da bateria', '12', 'V', 10),
  ('32000000-0000-4000-8000-000000000002'::uuid, 'parafusadeira-bosch-gsr-120-li', 'Kit', 'Quantidade de baterias', '2', null, 20),
  ('32000000-0000-4000-8000-000000000003'::uuid, 'compressor-portatil-vonder-cpv-12', 'Energia', 'Alimentacao', '12', 'V', 10),
  ('32000000-0000-4000-8000-000000000004'::uuid, 'compressor-portatil-vonder-cpv-12', 'Uso', 'Aplicacao principal', 'Calibragem automotiva', null, 20),
  ('32000000-0000-4000-8000-000000000005'::uuid, 'faca-tramontina-century-8', 'Dimensoes', 'Comprimento da lamina', '8', 'pol', 10),
  ('32000000-0000-4000-8000-000000000006'::uuid, 'faca-tramontina-century-8', 'Material', 'Lamina', 'Aco inoxidavel', null, 20),
  ('32000000-0000-4000-8000-000000000007'::uuid, 'carteira-legado-couro-compacta', 'Capacidade', 'Cartoes', '6', null, 10),
  ('32000000-0000-4000-8000-000000000008'::uuid, 'carteira-legado-couro-compacta', 'Material', 'Material principal', 'Couro', null, 20),
  ('32000000-0000-4000-8000-000000000009'::uuid, 'aparador-wahl-aqua-blade', 'Uso', 'Resistencia a agua', 'Sim', null, 10),
  ('32000000-0000-4000-8000-000000000010'::uuid, 'aparador-wahl-aqua-blade', 'Energia', 'Tipo', 'Recarregavel', null, 20),
  ('32000000-0000-4000-8000-000000000011'::uuid, 'camiseta-black-bear-masters-fibra-antiga', 'Material', 'Composicao', 'Algodao demonstrativo', null, 10),
  ('32000000-0000-4000-8000-000000000012'::uuid, 'camiseta-black-bear-masters-fibra-antiga', 'Colecao', 'Linha', 'Masters', null, 20)
) as spec(id, product_slug, group_name, key, value, unit, position)
join public.products p on p.slug = spec.product_slug
on conflict (id) do update
set product_id = excluded.product_id,
    group_name = excluded.group_name,
    specification_key = excluded.specification_key,
    specification_value = excluded.specification_value,
    unit = excluded.unit,
    position = excluded.position;

-- ============================================================
-- 6. OFERTAS DEMONSTRATIVAS
-- ============================================================
insert into public.offers (
  id, product_id, product_variant_id, retailer_id, affiliate_program_id,
  external_product_id, destination_url, affiliate_url,
  current_price_cents, previous_price_cents, shipping_price_cents,
  installment_count, installment_price_cents,
  availability, seller_name, verified_at, expires_at,
  status, last_update_source
)
select
  offer_data.id,
  p.id,
  offer_data.variant_id,
  r.id,
  ap.id,
  offer_data.external_id,
  offer_data.destination_url,
  offer_data.affiliate_url,
  offer_data.current_price,
  offer_data.previous_price,
  offer_data.shipping_price,
  offer_data.installment_count,
  offer_data.installment_price,
  'in_stock',
  r.name,
  now(),
  now() + interval '45 days',
  'active',
  'manual'
from (values
  ('41000000-0000-4000-8000-000000000001'::uuid, 'parafusadeira-bosch-gsr-120-li', null::uuid, 'amazon-brasil', 'DEMO-BOSCH-AMZ', 'https://example.com/produto/bosch-amazon', 'https://example.com/go/bosch-amazon', 47990::bigint, 59990::bigint, 0::bigint, 10::smallint, 4799::bigint),
  ('41000000-0000-4000-8000-000000000002'::uuid, 'parafusadeira-bosch-gsr-120-li', null::uuid, 'mercado-livre', 'DEMO-BOSCH-ML', 'https://example.com/produto/bosch-ml', 'https://example.com/go/bosch-ml', 48990::bigint, 56990::bigint, 0::bigint, 10::smallint, 4899::bigint),
  ('41000000-0000-4000-8000-000000000003'::uuid, 'compressor-portatil-vonder-cpv-12', null::uuid, 'magazine-luiza', 'DEMO-VONDER-MGL', 'https://example.com/produto/vonder-magalu', 'https://example.com/go/vonder-magalu', 23990::bigint, 29990::bigint, 1590::bigint, 6::smallint, 3998::bigint),
  ('41000000-0000-4000-8000-000000000004'::uuid, 'faca-tramontina-century-8', null::uuid, 'amazon-brasil', 'DEMO-FACA-AMZ', 'https://example.com/produto/faca-amazon', 'https://example.com/go/faca-amazon', 18990::bigint, 22990::bigint, 0::bigint, 4::smallint, 4748::bigint),
  ('41000000-0000-4000-8000-000000000005'::uuid, 'faca-tramontina-century-8', null::uuid, 'mercado-livre', 'DEMO-FACA-ML', 'https://example.com/produto/faca-ml', 'https://example.com/go/faca-ml', 19990::bigint, 23990::bigint, 0::bigint, 4::smallint, 4998::bigint),
  ('41000000-0000-4000-8000-000000000006'::uuid, 'carteira-legado-couro-compacta', null::uuid, 'shopee-brasil', 'DEMO-CARTEIRA-SHOPEE', 'https://example.com/produto/carteira-shopee', 'https://example.com/go/carteira-shopee', 12990::bigint, 15990::bigint, 990::bigint, 3::smallint, 4330::bigint),
  ('41000000-0000-4000-8000-000000000007'::uuid, 'aparador-wahl-aqua-blade', null::uuid, 'amazon-brasil', 'DEMO-WAHL-AMZ', 'https://example.com/produto/wahl-amazon', 'https://example.com/go/wahl-amazon', 35990::bigint, 42990::bigint, 0::bigint, 8::smallint, 4499::bigint),
  ('41000000-0000-4000-8000-000000000008'::uuid, 'camiseta-black-bear-masters-fibra-antiga', '71000000-0000-4000-8000-000000000002'::uuid, 'loja-black-bear', 'DEMO-BB-MASTERS-G', 'https://example.com/black-bear/masters-fibra-antiga-g', 'https://example.com/go/black-bear-masters-g', 8990::bigint, 9990::bigint, 1290::bigint, 2::smallint, 4495::bigint)
) as offer_data(
  id, product_slug, variant_id, retailer_slug, external_id,
  destination_url, affiliate_url, current_price, previous_price,
  shipping_price, installment_count, installment_price
)
join public.products p on p.slug = offer_data.product_slug
join public.retailers r on r.slug = offer_data.retailer_slug
join lateral (
  select program.id
  from public.affiliate_programs program
  where program.retailer_id = r.id
    and program.active = true
  order by program.created_at asc
  limit 1
) ap on true
on conflict (id) do update
set product_id = excluded.product_id,
    product_variant_id = excluded.product_variant_id,
    retailer_id = excluded.retailer_id,
    affiliate_program_id = excluded.affiliate_program_id,
    external_product_id = excluded.external_product_id,
    destination_url = excluded.destination_url,
    affiliate_url = excluded.affiliate_url,
    current_price_cents = excluded.current_price_cents,
    previous_price_cents = excluded.previous_price_cents,
    shipping_price_cents = excluded.shipping_price_cents,
    installment_count = excluded.installment_count,
    installment_price_cents = excluded.installment_price_cents,
    availability = excluded.availability,
    seller_name = excluded.seller_name,
    verified_at = excluded.verified_at,
    expires_at = excluded.expires_at,
    status = excluded.status,
    last_update_source = excluded.last_update_source;

-- Historico adicional para alimentar os graficos.
insert into public.price_history (
  offer_id, price_cents, shipping_price_cents, availability, captured_at, source
)
select o.id, history.price_cents, history.shipping_cents, 'in_stock', history.captured_at, 'manual'
from public.offers o
join (values
  ('41000000-0000-4000-8000-000000000001'::uuid, 56990::bigint, 0::bigint, '2026-05-15 10:00:00-03'::timestamptz),
  ('41000000-0000-4000-8000-000000000001'::uuid, 52990::bigint, 0::bigint, '2026-06-15 10:00:00-03'::timestamptz),
  ('41000000-0000-4000-8000-000000000001'::uuid, 49990::bigint, 0::bigint, '2026-07-01 10:00:00-03'::timestamptz),
  ('41000000-0000-4000-8000-000000000004'::uuid, 21990::bigint, 0::bigint, '2026-05-15 10:00:00-03'::timestamptz),
  ('41000000-0000-4000-8000-000000000004'::uuid, 20990::bigint, 0::bigint, '2026-06-15 10:00:00-03'::timestamptz),
  ('41000000-0000-4000-8000-000000000007'::uuid, 41990::bigint, 0::bigint, '2026-05-15 10:00:00-03'::timestamptz),
  ('41000000-0000-4000-8000-000000000007'::uuid, 38990::bigint, 0::bigint, '2026-06-15 10:00:00-03'::timestamptz)
) as history(offer_id, price_cents, shipping_cents, captured_at)
  on history.offer_id = o.id
on conflict (offer_id, captured_at) do nothing;

-- ============================================================
-- 7. AVALIACOES E TESTE DE FIBRA
-- ============================================================
insert into public.editorial_reviews (
  id, product_id, title, summary, verdict, review_method, status, published_at
)
select
  review_data.id,
  p.id,
  review_data.title,
  review_data.summary,
  review_data.verdict,
  'Avaliacao editorial demonstrativa baseada em criterios do prototipo.',
  'published',
  '2026-07-02 09:00:00-03'::timestamptz
from (values
  ('51000000-0000-4000-8000-000000000001'::uuid, 'parafusadeira-bosch-gsr-120-li', 'Bosch GSR 120-LI: vale a compra?', 'Conjunto equilibrado para manutencao e reparos residenciais.', 'Recomendada para uso domestico frequente e projetos leves.'),
  ('51000000-0000-4000-8000-000000000002'::uuid, 'compressor-portatil-vonder-cpv-12', 'Compressor Vonder CPV 12: util no porta-malas?', 'Equipamento simples para emergencias de calibragem.', 'Boa compra quando o objetivo e ter uma solucao compacta de emergencia.'),
  ('51000000-0000-4000-8000-000000000003'::uuid, 'faca-tramontina-century-8', 'Faca Century 8: uma boa faca principal?', 'Modelo versatil para cozinha e churrasco.', 'Entrega bom equilibrio para quem cuida da afiacao e da conservacao.'),
  ('51000000-0000-4000-8000-000000000004'::uuid, 'carteira-legado-couro-compacta', 'Carteira compacta: menos volume no bolso', 'Produto ficticio com proposta minimalista.', 'Indicada para quem carrega poucos cartoes e prioriza simplicidade.'),
  ('51000000-0000-4000-8000-000000000005'::uuid, 'aparador-wahl-aqua-blade', 'Wahl Aqua Blade: versatilidade no cuidado pessoal', 'Aparador demonstrativo para barba curta e acabamento.', 'Boa escolha para manutencao frequente, mas nao substitui todos os tipos de barbeador.'),
  ('51000000-0000-4000-8000-000000000006'::uuid, 'camiseta-black-bear-masters-fibra-antiga', 'Black Bear Masters: identidade old school', 'Peca conceitual que conecta jiu-jitsu, historia e constancia.', 'Produto de marca propria com forte potencial de comunidade e presente.')
) as review_data(id, product_slug, title, summary, verdict)
join public.products p on p.slug = review_data.product_slug
on conflict (id) do update
set product_id = excluded.product_id,
    title = excluded.title,
    summary = excluded.summary,
    verdict = excluded.verdict,
    review_method = excluded.review_method,
    status = excluded.status,
    published_at = excluded.published_at;

insert into public.review_scores (
  review_id, criterion_id, score, explanation
)
select
  review_data.review_id,
  rc.id,
  score_data.score,
  score_data.explanation
from (values
  ('51000000-0000-4000-8000-000000000001'::uuid, 8.8::numeric, 9.0::numeric, 8.4::numeric, 8.2::numeric, 8.9::numeric),
  ('51000000-0000-4000-8000-000000000002'::uuid, 8.0::numeric, 8.6::numeric, 7.8::numeric, 7.5::numeric, 8.4::numeric),
  ('51000000-0000-4000-8000-000000000003'::uuid, 8.4::numeric, 8.8::numeric, 8.5::numeric, 8.0::numeric, 8.7::numeric),
  ('51000000-0000-4000-8000-000000000004'::uuid, 8.1::numeric, 8.0::numeric, 8.7::numeric, 7.0::numeric, 8.2::numeric),
  ('51000000-0000-4000-8000-000000000005'::uuid, 8.0::numeric, 8.7::numeric, 8.1::numeric, 7.8::numeric, 8.0::numeric),
  ('51000000-0000-4000-8000-000000000006'::uuid, 8.5::numeric, 8.6::numeric, 9.0::numeric, 7.5::numeric, 8.3::numeric)
) as review_data(review_id, durability, utility, finish, warranty, value_for_money)
cross join lateral (values
  ('durability', review_data.durability, 'Construcao e durabilidade avaliadas no contexto de uso proposto.'),
  ('utility', review_data.utility, 'Capacidade de resolver o problema principal do usuario.'),
  ('finish', review_data.finish, 'Qualidade percebida de materiais, montagem e acabamento.'),
  ('warranty', review_data.warranty, 'Cobertura e suporte considerados na avaliacao demonstrativa.'),
  ('value_for_money', review_data.value_for_money, 'Equilibrio entre preco demonstrativo, utilidade e durabilidade.')
) as score_data(code, score, explanation)
join public.review_criteria rc on rc.code = score_data.code
on conflict (review_id, criterion_id) do update
set score = excluded.score,
    explanation = excluded.explanation,
    updated_at = now();

-- ============================================================
-- 8. CONTEUDOS EDITORIAIS
-- ============================================================
insert into public.content_posts (
  id, type, title, slug, excerpt, body, status, published_at,
  seo_title, seo_description
)
values
  (
    '61000000-0000-4000-8000-000000000001',
    'buying_guide',
    'Como escolher uma parafusadeira para uso domestico',
    'como-escolher-parafusadeira-uso-domestico',
    'Um guia direto para escolher potencia, bateria e kit sem gastar mais do que o necessario.',
    jsonb_build_object(
      'version', 1,
      'blocks', jsonb_build_array(
        jsonb_build_object('type', 'paragraph', 'text', 'Comece pelo tipo de trabalho que sera realizado. Para montagem e manutencao residencial, controle e ergonomia costumam ser mais importantes do que potencia extrema.'),
        jsonb_build_object('type', 'heading', 'level', 2, 'text', 'O que comparar'),
        jsonb_build_object('type', 'list', 'items', jsonb_build_array('Tensao e torque', 'Quantidade de baterias', 'Peso e empunhadura', 'Garantia e assistencia'))
      )
    ),
    'published',
    '2026-07-03 09:00:00-03',
    'Como escolher uma parafusadeira para casa | Homem de Fibra',
    'Veja os criterios essenciais para escolher uma parafusadeira domestica sem desperdiçar dinheiro.'
  ),
  (
    '61000000-0000-4000-8000-000000000002',
    'worth_it',
    'Faca de cozinha mais cara realmente vale a pena?',
    'faca-de-cozinha-mais-cara-vale-a-pena',
    'O preco sozinho nao determina corte, conforto ou durabilidade.',
    jsonb_build_object(
      'version', 1,
      'blocks', jsonb_build_array(
        jsonb_build_object('type', 'paragraph', 'text', 'Uma faca melhor pode entregar geometria, equilibrio e tratamento termico superiores, mas ainda exige uso e manutencao adequados.'),
        jsonb_build_object('type', 'quote', 'text', 'A melhor compra e a faca adequada ao uso e ao cuidado que o usuario realmente tera.')
      )
    ),
    'published',
    '2026-07-03 09:10:00-03',
    'Faca cara vale a pena? | Homem de Fibra',
    'Entenda quais caracteristicas justificam o preco de uma faca de cozinha.'
  ),
  (
    '61000000-0000-4000-8000-000000000003',
    'brand_story',
    'Masters: a fibra de quem continua no tatame',
    'black-bear-masters-fibra-de-quem-continua',
    'A proposta da linha Masters da Black Bear nasce da constancia, da historia e da disciplina.',
    jsonb_build_object(
      'version', 1,
      'blocks', jsonb_build_array(
        jsonb_build_object('type', 'paragraph', 'text', 'A linha Masters representa quem acumulou responsabilidades, cicatrizes e experiencia sem abandonar a vontade de aprender.'),
        jsonb_build_object('type', 'heading', 'level', 2, 'text', 'Old school nao significa parado no tempo'),
        jsonb_build_object('type', 'paragraph', 'text', 'Significa preservar respeito, compromisso e tecnica enquanto o corpo e a vida mudam.')
      )
    ),
    'published',
    '2026-07-03 09:20:00-03',
    'Black Bear Masters: fibra e constancia | Homem de Fibra',
    'Conheca o conceito da linha Masters da Black Bear para praticantes old school.'
  )
on conflict (id) do update
set type = excluded.type,
    title = excluded.title,
    slug = excluded.slug,
    excerpt = excluded.excerpt,
    body = excluded.body,
    status = excluded.status,
    published_at = excluded.published_at,
    seo_title = excluded.seo_title,
    seo_description = excluded.seo_description;

insert into public.content_category_links (content_id, category_id)
select cp.id, cc.id
from (values
  ('61000000-0000-4000-8000-000000000001'::uuid, 'guias-de-compra'),
  ('61000000-0000-4000-8000-000000000002'::uuid, 'vale-o-preco'),
  ('61000000-0000-4000-8000-000000000003'::uuid, 'historias-de-fibra')
) as relation(content_id, category_slug)
join public.content_posts cp on cp.id = relation.content_id
join public.content_categories cc on cc.slug = relation.category_slug
on conflict do nothing;

insert into public.content_product_links (
  content_id, product_id, relation_type, position
)
select relation.content_id, p.id, relation.relation_type, relation.position
from (values
  ('61000000-0000-4000-8000-000000000001'::uuid, 'parafusadeira-bosch-gsr-120-li', 'recommended', 10),
  ('61000000-0000-4000-8000-000000000002'::uuid, 'faca-tramontina-century-8', 'reviewed', 10),
  ('61000000-0000-4000-8000-000000000003'::uuid, 'camiseta-black-bear-masters-fibra-antiga', 'featured', 10)
) as relation(content_id, product_slug, relation_type, position)
join public.products p on p.slug = relation.product_slug
on conflict do nothing;

insert into public.system_settings (key, value, description)
values (
  'demo_data_loaded',
  jsonb_build_object('loaded', true, 'version', 1, 'loaded_at', now()),
  'Indica que os dados ficticios de homologacao foram carregados.'
)
on conflict (key) do update
set value = excluded.value,
    description = excluded.description,
    updated_at = now();

commit;
