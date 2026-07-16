import Image from "next/image";
import Link from "next/link";
import { CheckCircle2, ExternalLink, Star } from "lucide-react";
import { notFound } from "next/navigation";
import { OutboundOfferLink } from "@/components/commerce/outbound-offer-link";
import { getEditorialContent, getProductCards } from "@/lib/catalog";
import { formatCurrency, formatVerifiedRelative } from "@/lib/utils";

function recommendationSlug(contentSlug: string) {
  if (contentSlug.includes("parafusadeira")) return "parafusadeira-bosch-gsr-120-li";
  if (contentSlug.includes("faca")) return "faca-tramontina-century-8";
  return "camiseta-black-bear-masters-fibra-antiga";
}

export default async function GuidePage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const [contents, products] = await Promise.all([getEditorialContent(), getProductCards()]);
  const content = contents.find((item) => item.slug === slug);
  if (!content) notFound();
  const recommended = products.find((product) => product.slug === recommendationSlug(content.slug)) ?? products[0];
  const directSale = recommended?.brandName === "Black Bear";

  return (
    <article className="bg-[var(--sand)] py-14">
      <div className="container-fibra max-w-4xl">
        <p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">{content.category}</p>
        <h1 className="mt-4 font-display text-4xl font-black uppercase leading-none md:text-6xl">{content.title}</h1>
        <p className="mt-6 text-xl leading-8 text-[var(--muted)]">{content.excerpt}</p>

        <div className="prose-fibra mt-10 space-y-6 border-t border-[var(--line)] pt-10">
          <p>Antes de comprar, observe o tipo de uso, a frequência, a assistência disponível e a faixa de preço em que o produto realmente entrega valor.</p>
          <h2 className="font-display text-3xl font-black uppercase">O que foi considerado</h2>
          <p>Uso real, construção, garantia, manutenção, preço, alternativas e situações em que a escolha deixa de fazer sentido.</p>
          <blockquote className="border-l-4 border-[var(--green)] bg-white p-6 font-bold leading-7">A melhor recomendação não é a mais cara. É a que resolve o problema certo, na faixa de preço correta.</blockquote>
          <h2 className="font-display text-3xl font-black uppercase">Decisão rápida</h2>
          <ul className="space-y-3">
            <li className="flex gap-2"><CheckCircle2 className="mt-1 shrink-0 text-[var(--green)]" size={18} /> Compare o preço total com frete.</li>
            <li className="flex gap-2"><CheckCircle2 className="mt-1 shrink-0 text-[var(--green)]" size={18} /> Verifique se a potência ou especificação atende ao seu uso.</li>
            <li className="flex gap-2"><CheckCircle2 className="mt-1 shrink-0 text-[var(--green)]" size={18} /> Prefira assistência e garantia compatíveis com o investimento.</li>
          </ul>
        </div>

        {recommended ? (
          <section className="mt-12 overflow-hidden rounded-2xl border border-[var(--line)] bg-white shadow-lg shadow-black/5">
            <div className="grid gap-6 p-6 md:grid-cols-[220px_1fr] md:p-8">
              <div className="relative aspect-square overflow-hidden rounded-xl bg-[var(--sand)]">
                {recommended.discountPercentage ? <span className="absolute left-3 top-3 z-10 rounded-md bg-[var(--copper)] px-2.5 py-1 text-xs font-black text-white">-{Math.round(recommended.discountPercentage)}% OFF</span> : null}
                <Image src={recommended.imageUrl} alt={recommended.name} fill className="object-contain p-6" />
              </div>
              <div>
                <p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">Recomendação final</p>
                <h2 className="mt-2 font-display text-3xl font-black uppercase">{recommended.name}</h2>
                <p className="mt-3 leading-7 text-[var(--muted)]">{recommended.shortDescription}</p>
                <div className="mt-4 flex flex-wrap items-center gap-4"><span className="inline-flex items-center gap-1 text-sm font-black"><Star size={17} className="fill-[var(--copper)] text-[var(--copper)]" /> Teste de Fibra {recommended.fiberScore.toFixed(1)}</span><span className="text-sm text-[var(--muted)]">{formatVerifiedRelative(recommended.verifiedAt)}</span></div>
                <div className="mt-5 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                  <div>{recommended.previousPriceCents ? <p className="text-xs text-[var(--muted)] line-through">{formatCurrency(recommended.previousPriceCents)}</p> : null}<p className="font-display text-4xl font-black">{formatCurrency(recommended.currentPriceCents)}</p></div>
                  <OutboundOfferLink
                    offerId={recommended.offerId}
                    productSlug={recommended.slug}
                    source="editorial_recommendation"
                    campaign={directSale ? "black_bear_direct_sale" : "seo_purchase_intent"}
                    className="inline-flex min-h-12 items-center justify-center gap-2 rounded-lg bg-[var(--copper)] px-6 text-sm font-black uppercase tracking-wider text-white hover:bg-[var(--copper-dark)]"
                    ariaLabel={`${directSale ? "Garantir" : "Conferir oferta de"} ${recommended.name} em nova aba`}
                  >
                    {directSale ? "Garantir minha camiseta" : "Conferir melhor oferta"} <ExternalLink size={17} />
                  </OutboundOfferLink>
                </div>
                <Link href={`/produto/${recommended.slug}`} className="mt-4 inline-block text-sm font-bold text-[var(--charcoal)] underline underline-offset-4">Ler análise completa</Link>
              </div>
            </div>
          </section>
        ) : null}
      </div>
    </article>
  );
}
