# Homem de Fibra — Sprint 0 navegável

Base executável do MVP: Next.js 16, React 19, Tailwind CSS 4, Supabase preparado e fallback local para demonstração.

## O que já está funcionando

- Homepage responsiva com Sistema Fibra;
- categorias, ofertas, busca e página de produto;
- Teste de Fibra, comparação de lojas e conteúdo editorial;
- favoritos locais;
- landing page Black Bear;
- painel administrativo demonstrativo;
- rota segura de redirecionamento preparada para ofertas;
- integração com `product_cards_view`, `products`, `offers` e `search_products` quando o Supabase estiver configurado;
- migrations completas em `supabase/migrations`.

## Executar localmente

```bash
npm install
cp .env.example .env.local
npm run dev
```

Acesse `http://localhost:3000`.

Sem chaves do Supabase, o projeto entra automaticamente no modo demonstrativo local.

## Conectar ao Supabase

1. Crie um projeto no Supabase.
2. Execute os arquivos de `supabase/migrations` na ordem numérica.
3. Copie `.env.example` para `.env.local`.
4. Preencha:

```text
NEXT_PUBLIC_SUPABASE_URL
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
```

5. Reinicie `npm run dev`.

## Atenção antes de publicar

- `006_demo_data.sql` contém links e preços fictícios;
- formulários do clube e login ainda são visuais;
- configure Auth, Resend e Edge Function antes de coletar dados;
- revise imagens e direitos de uso;
- defina domínio, políticas legais e programas de afiliados reais.

## Rotas principais

```text
/                  homepage
/ofertas           ofertas verificadas
/categorias        categorias
/categoria/[slug]  catálogo filtrado
/produto/[slug]    análise de produto
/busca?q=...       busca
/guias             conteúdo editorial
/black-bear        marca própria
/favoritos         itens salvos localmente
/admin             painel demonstrativo
```

## Próximo sprint

- autenticação real;
- CRUD administrativo conectado às RPCs;
- upload de imagens;
- editor de produtos e ofertas;
- alertas e fila de e-mails;
- testes automatizados e implantação na Vercel.

## Auditoria de monetização

Execute:

```bash
npm run audit:monetization
```

O projeto centraliza links comerciais, tracking, CTA móvel, comparação de preços e recomendações editoriais. Consulte `AUDITORIA_MONETIZACAO.md` para a lista completa e para as variáveis que precisam ser substituídas antes da publicação.
