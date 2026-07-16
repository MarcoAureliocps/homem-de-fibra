-- Homem de Fibra
-- Migration 002: dados iniciais do MVP
-- Execute depois de 001_schema.sql.

begin;

-- ============================================================
-- 1. CATEGORIAS PRINCIPAIS
-- ============================================================
insert into public.categories (name, slug, description, icon_name, position)
values
  ('Oficina', 'oficina', 'Ferramentas, medicao, organizacao e equipamentos para manutencao e projetos.', 'wrench', 10),
  ('Garagem', 'garagem', 'Cuidados automotivos, acessorios, emergencia e organizacao.', 'car', 20),
  ('Churrasco', 'churrasco', 'Facas culinarias, grelhas, tabuas, panelas e equipamentos para preparar alimentos.', 'flame', 30),
  ('Estilo', 'estilo', 'Roupas e acessorios masculinos duraveis e atemporais.', 'shirt', 40),
  ('Barbearia', 'barbearia', 'Maquinas, aparadores e produtos para cuidado masculino.', 'scissors', 50),
  ('Forca e Disciplina', 'forca-e-disciplina', 'Equipamentos e produtos para treino, artes marciais e recuperacao.', 'shield', 60)
on conflict (slug) do nothing;

-- ============================================================
-- 2. SUBCATEGORIAS
-- ============================================================
with parent as (select id from public.categories where slug = 'oficina')
insert into public.categories (parent_id, name, slug, description, position)
select parent.id, child.name, child.slug, child.description, child.position
from parent
cross join (values
  ('Ferramentas manuais', 'ferramentas-manuais', 'Chaves, alicates, martelos e ferramentas essenciais.', 10),
  ('Ferramentas eletricas', 'ferramentas-eletricas', 'Furadeiras, parafusadeiras, serras e equipamentos eletricos.', 20),
  ('Medicao', 'medicao', 'Trenas, niveis, multimetros e instrumentos de precisao.', 30),
  ('Organizacao de oficina', 'organizacao-oficina', 'Caixas, paineis, bancadas e organizadores.', 40),
  ('Protecao', 'protecao-oficina', 'Luvas, oculos e equipamentos de protecao individual.', 50)
) as child(name, slug, description, position)
on conflict (slug) do nothing;

with parent as (select id from public.categories where slug = 'garagem')
insert into public.categories (parent_id, name, slug, description, position)
select parent.id, child.name, child.slug, child.description, child.position
from parent
cross join (values
  ('Cuidados com o carro', 'cuidados-com-o-carro', 'Limpeza, acabamento e conservacao automotiva.', 10),
  ('Acessorios automotivos', 'acessorios-automotivos', 'Itens uteis para conforto, organizacao e viagem.', 20),
  ('Emergencia automotiva', 'emergencia-automotiva', 'Compressores, cabos, lanternas e kits de emergencia.', 30),
  ('Motociclismo', 'motociclismo', 'Acessorios e equipamentos para motociclistas.', 40)
) as child(name, slug, description, position)
on conflict (slug) do nothing;

with parent as (select id from public.categories where slug = 'churrasco')
insert into public.categories (parent_id, name, slug, description, position)
select parent.id, child.name, child.slug, child.description, child.position
from parent
cross join (values
  ('Facas culinarias', 'facas-culinarias', 'Facas, cutelos e chairas para preparo de alimentos.', 10),
  ('Tabuas', 'tabuas', 'Tabuas de corte e servico em materiais duraveis.', 20),
  ('Churrasqueiras e grelhas', 'churrasqueiras-e-grelhas', 'Equipamentos para assar e grelhar.', 30),
  ('Panelas de ferro', 'panelas-de-ferro', 'Panelas, frigideiras e chapas de ferro.', 40),
  ('Cafe', 'cafe', 'Cafeteiras, moedores, canecas e acessorios.', 50)
) as child(name, slug, description, position)
on conflict (slug) do nothing;

with parent as (select id from public.categories where slug = 'estilo')
insert into public.categories (parent_id, name, slug, description, position)
select parent.id, child.name, child.slug, child.description, child.position
from parent
cross join (values
  ('Camisetas', 'camisetas', 'Camisetas masculinas e colecoes proprias.', 10),
  ('Botas', 'botas', 'Botas e calcados resistentes para uso diario.', 20),
  ('Carteiras e cintos', 'carteiras-e-cintos', 'Acessorios funcionais em couro e outros materiais.', 30),
  ('Relogios', 'relogios', 'Relogios classicos, esportivos e resistentes.', 40),
  ('Bolsas e mochilas', 'bolsas-e-mochilas', 'Mochilas e bolsas para trabalho, treino e viagem.', 50)
) as child(name, slug, description, position)
on conflict (slug) do nothing;

with parent as (select id from public.categories where slug = 'barbearia')
insert into public.categories (parent_id, name, slug, description, position)
select parent.id, child.name, child.slug, child.description, child.position
from parent
cross join (values
  ('Maquinas e aparadores', 'maquinas-e-aparadores', 'Maquinas para cabelo, barba e acabamento.', 10),
  ('Barbear tradicional', 'barbear-tradicional', 'Navalhas, pincéis, sabonetes e acessorios.', 20),
  ('Cuidados para barba', 'cuidados-para-barba', 'Oleos, balsamos, pentes e escovas.', 30),
  ('Perfumes', 'perfumes', 'Fragrancias masculinas selecionadas.', 40)
) as child(name, slug, description, position)
on conflict (slug) do nothing;

with parent as (select id from public.categories where slug = 'forca-e-disciplina')
insert into public.categories (parent_id, name, slug, description, position)
select parent.id, child.name, child.slug, child.description, child.position
from parent
cross join (values
  ('Jiu-jitsu', 'jiu-jitsu', 'Roupas e acessorios para praticantes de jiu-jitsu.', 10),
  ('Boxe e lutas', 'boxe-e-lutas', 'Luvas, aparadores e equipamentos de treino.', 20),
  ('Treino funcional', 'treino-funcional', 'Kettlebells, elasticos e equipamentos para treino.', 30),
  ('Recuperacao', 'recuperacao', 'Produtos para mobilidade e recuperacao muscular.', 40)
) as child(name, slug, description, position)
on conflict (slug) do nothing;

-- ============================================================
-- 3. CRITERIOS DO TESTE DE FIBRA
-- ============================================================
insert into public.review_criteria (
  code, label, description, default_weight, position
)
values
  ('durability', 'Resistencia', 'Qualidade construtiva e capacidade de suportar o uso proposto.', 1.50, 10),
  ('utility', 'Utilidade', 'Capacidade de resolver bem o problema para o qual foi criado.', 1.50, 20),
  ('finish', 'Acabamento', 'Qualidade visual, montagem, materiais e detalhes.', 1.00, 30),
  ('warranty', 'Garantia', 'Cobertura, suporte e confiabilidade do fabricante.', 1.00, 40),
  ('consumer_reputation', 'Reputacao dos compradores', 'Consistencia das avaliacoes e problemas recorrentes.', 1.00, 50),
  ('maintenance', 'Manutencao', 'Facilidade de conservar, limpar, reparar ou substituir componentes.', 0.75, 60),
  ('value_for_money', 'Custo-beneficio', 'Equilibrio entre preco, qualidade, durabilidade e desempenho.', 1.50, 70),
  ('safety', 'Seguranca', 'Protecoes, confiabilidade de uso e riscos relevantes.', 1.00, 80)
on conflict (code) do update
set label = excluded.label,
    description = excluded.description,
    default_weight = excluded.default_weight,
    position = excluded.position,
    active = true;

-- Pesos especiais para Oficina.
insert into public.category_review_weights (category_id, criterion_id, weight)
select c.id, rc.id,
  case rc.code
    when 'durability' then 2.00
    when 'utility' then 1.75
    when 'warranty' then 1.50
    when 'safety' then 1.50
    when 'value_for_money' then 1.75
    else rc.default_weight
  end
from public.categories c
cross join public.review_criteria rc
where c.slug = 'oficina'
on conflict (category_id, criterion_id) do update
set weight = excluded.weight;

-- Pesos especiais para Estilo.
insert into public.category_review_weights (category_id, criterion_id, weight)
select c.id, rc.id,
  case rc.code
    when 'durability' then 1.50
    when 'finish' then 1.75
    when 'maintenance' then 1.25
    when 'value_for_money' then 1.50
    when 'safety' then 0.50
    else rc.default_weight
  end
from public.categories c
cross join public.review_criteria rc
where c.slug = 'estilo'
on conflict (category_id, criterion_id) do update
set weight = excluded.weight;

-- ============================================================
-- 4. MARCA PROPRIA E LOJAS INICIAIS
-- ============================================================
insert into public.brands (
  name, slug, description, is_house_brand, active
)
values (
  'Black Bear',
  'black-bear',
  'Marca propria de forca, disciplina e respeito, com foco inicial no universo do jiu-jitsu.',
  true,
  true
)
on conflict (slug) do update
set description = excluded.description,
    is_house_brand = true,
    active = true;

insert into public.retailers (name, slug, website_url, active)
values
  ('Amazon Brasil', 'amazon-brasil', 'https://www.amazon.com.br', true),
  ('Mercado Livre', 'mercado-livre', 'https://www.mercadolivre.com.br', true),
  ('Shopee Brasil', 'shopee-brasil', 'https://shopee.com.br', true),
  ('Magazine Luiza', 'magazine-luiza', 'https://www.magazineluiza.com.br', true),
  ('KaBuM!', 'kabum', 'https://www.kabum.com.br', true)
on conflict (slug) do update
set website_url = excluded.website_url,
    active = true;

-- Programas inicialmente manuais; altere quando as credenciais e integracoes forem aprovadas.
insert into public.affiliate_programs (
  retailer_id, name, integration_type, active
)
select r.id, r.name || ' - Cadastro manual', 'manual', true
from public.retailers r
on conflict (retailer_id, name) do nothing;

-- ============================================================
-- 5. CATEGORIAS EDITORIAIS E CONFIGURACOES
-- ============================================================
insert into public.content_categories (name, slug, description)
values
  ('Guias de compra', 'guias-de-compra', 'Conteudos para ajudar o usuario a escolher o produto certo.'),
  ('Comparativos', 'comparativos', 'Comparacoes objetivas entre produtos concorrentes.'),
  ('Vale o preco?', 'vale-o-preco', 'Analises diretas sobre custo-beneficio e momento de compra.'),
  ('Presentes', 'presentes', 'Selecoes de presentes por perfil e faixa de preco.'),
  ('Historias de Fibra', 'historias-de-fibra', 'Conteudo editorial sobre oficio, disciplina, legado e conhecimento.')
on conflict (slug) do update
set description = excluded.description,
    active = true;

insert into public.system_settings (key, value, description)
values
  ('offer_stale_after_hours', '72'::jsonb, 'Horas sem verificacao antes de a oferta entrar em revisao.'),
  ('price_history_public_days', '365'::jsonb, 'Periodo padrao exibido no grafico publico.'),
  ('club_weekly_digest_enabled', 'true'::jsonb, 'Ativa a preparacao do resumo semanal do clube.'),
  ('default_currency', '"BRL"'::jsonb, 'Moeda padrao do projeto.'),
  ('site_name', '"Homem de Fibra"'::jsonb, 'Nome publico da plataforma.'),
  ('site_tagline', '"Produtos que cumprem o que prometem."'::jsonb, 'Assinatura principal da marca.')
on conflict (key) do update
set value = excluded.value,
    description = excluded.description,
    updated_at = timezone('utc', now());

commit;
