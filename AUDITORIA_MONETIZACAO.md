# Auditoria de monetização — Homem de Fibra

## Implementado

- Links de saída centralizados no componente `OutboundOfferLink`.
- Abertura em nova aba com `target="_blank"`.
- `rel="sponsored noopener noreferrer"` em todos os CTAs comerciais.
- Rota `/go/[offerId]` com registro em `click_events` quando o Supabase está configurado.
- Cookie de sessão anônimo com hash SHA-256 para análise de cliques, sem armazenar IP completo.
- Preferência pelo `affiliate_url` gravado na oferta.
- Aplicação de `tracking_parameter` configurado no programa de afiliados.
- Inclusão automática do Associate Tag da Amazon quando necessário.
- Parâmetros UTM nos links demonstrativos.
- CTA móvel persistente após a rolagem da primeira dobra.
- Comparação ordenada pelo custo total, incluindo frete informado.
- Selo “MELHOR PREÇO” na primeira oferta.
- Horário de verificação exibido em formato relativo.
- Card comercial ao final de todos os guias demonstrativos.
- CTA direto da Black Bear separado dos links de afiliados.
- Captura de e-mail e WhatsApp na homepage e no rodapé.
- Uso do cobre restrito a CTAs comerciais, descontos e estrelas técnicas.
- Fundo areia predominante em catálogo, páginas editoriais e produto.

## Configuração obrigatória antes da produção

1. Trocar `AMAZON_ASSOCIATE_TAG` pelo identificador aprovado da conta.
2. Preencher `affiliate_url` de cada oferta com o deep link fornecido pelo programa parceiro.
3. Configurar `BLACK_BEAR_STORE_URL` com a URL real do checkout ou da loja própria.
4. Configurar Supabase e executar as migrations.
5. Validar as regras específicas de tracking de cada programa de afiliados.
