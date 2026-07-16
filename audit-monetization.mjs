import { readFileSync } from "node:fs";

const checks = [
  ["src/components/commerce/outbound-offer-link.tsx", 'target="_blank"', "links de saída em nova aba"],
  ["src/components/commerce/outbound-offer-link.tsx", 'rel="sponsored noopener noreferrer"', "rel seguro e patrocinado"],
  ["src/app/go/[offerId]/route.ts", 'from("click_events").insert', "registro de clique de saída"],
  ["src/app/go/[offerId]/route.ts", "appendAmazonTagIfNeeded", "tracking de afiliado Amazon"],
  ["src/components/commerce/sticky-offer-bar.tsx", "window.scrollY", "CTA móvel após rolagem"],
  ["src/app/produto/[slug]/page.tsx", "Melhor preço", "tag de melhor preço"],
  ["src/app/produto/[slug]/page.tsx", ".sort(", "ordenação da comparação"],
  ["src/app/guias/[slug]/page.tsx", "Recomendação final", "fechamento comercial editorial"],
  ["src/components/home/club-section.tsx", "descontos históricos de até 50%", "proposta de valor do clube"],
  ["src/components/layout/footer.tsx", "Descontos históricos direto no WhatsApp", "captura de leads no rodapé"],
];

let failed = false;
for (const [file, needle, label] of checks) {
  const content = readFileSync(file, "utf8");
  const ok = content.includes(needle);
  console.log(`${ok ? "✓" : "✗"} ${label}`);
  if (!ok) failed = true;
}

if (failed) process.exit(1);
