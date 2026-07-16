import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { AlertTriangle, Check, ExternalLink, Heart, ShieldCheck, Star } from "lucide-react";
import { notFound } from "next/navigation";
import { FiberScore } from "@/components/catalog/fiber-score";
import { OutboundOfferLink } from "@/components/commerce/outbound-offer-link";
import { StickyOfferBar } from "@/components/commerce/sticky-offer-bar";
import { getProductBySlug } from "@/lib/catalog";
import { formatCurrency, formatVerifiedRelative } from "@/lib/utils";

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  const product = await getProductBySlug(slug);
  return { title: product?.name ?? "Produto", description: product?.shortDescription };
}

export default async function ProductPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const product = await getProductBySlug(slug);
  if (!product) notFound();

  const sortedOffers = [...product.offers].sort(
    (a, b) => a.priceCents + (a.shippingCents ?? 0) - (b.priceCents + (b.shippingCents ?? 0)),
  );
  const bestOffer = sortedOffers[0];
  const directSale = product.brandName === "Black Bear";

  return (
    <>
      <div className="border-b border-[var(--line)] bg-[var(--sand)]">
        <div className="container-fibra py-4 text-xs text-[var(--muted)]">
          <Link href="/">Início</Link> / <Link href={`/categoria/${product.categorySlug}`}>{product.categoryName}</Link> / {product.name}
        </div>
      </div>

      <section className="bg-[var(--sand)]">
        <div className="container-fibra grid gap-10 py-10 lg:grid-cols-[1fr_.9fr]">
          <div className="relative aspect-square overflow-hidden rounded-2xl border border-[var(--line)] bg-white">
            {product.discountPercentage ? <span className="absolute left-5 top-5 z-10 rounded-md bg-[var(--copper)] px-3 py-1.5 text-sm font-black text-white">-{Math.round(product.discountPercentage)}% OFF</span> : null}
            <Image src={product.imageUrl} alt={product.name} fill priority className="object-contain p-12" />
          </div>

          <div className="py-2">
            <p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">{product.brandName} · {product.categoryName}</p>
            <h1 className="mt-4 font-display text-4xl font-black uppercase leading-[1.02] md:text-5xl">{product.name}</h1>
            <p className="mt-4 text-lg leading-8 text-[var(--muted)]">{product.shortDescription}</p>
            <div className="mt-6 flex flex-wrap items-center gap-4">
              <FiberScore score={product.fiberScore} />
              <span className="inline-flex items-center gap-1.5 text-sm font-black"><Star size={18} className="fill-[var(--copper)] text-[var(--copper)]" /> Nota técnica {product.fiberScore.toFixed(1)}</span>
            </div>

            <div className="mt-8 rounded-xl border border-[var(--line)] bg-white p-6 shadow-sm">
              <p className="text-xs font-bold uppercase tracking-wider text-[var(--green)]">Melhor oferta encontrada</p>
              {product.previousPriceCents ? <p className="mt-2 text-sm text-[var(--muted)]">De <span className="line-through">{formatCurrency(product.previousPriceCents)}</span></p> : null}
              <p className="font-display text-5xl font-black">{formatCurrency(product.currentPriceCents)}</p>
              <p className="mt-2 text-sm text-[var(--muted)]">{product.retailerName} · {formatVerifiedRelative(product.verifiedAt)}</p>
              <OutboundOfferLink
                offerId={product.offerId}
                productSlug={product.slug}
                source="product_hero"
                campaign={directSale ? "black_bear_direct_sale" : "best_offer"}
                className="mt-5 flex min-h-13 w-full items-center justify-center gap-2 rounded-lg bg-[var(--copper)] px-5 text-sm font-black uppercase tracking-wider text-white hover:bg-[var(--copper-dark)]"
                ariaLabel={`${directSale ? "Garantir" : "Conferir oferta de"} ${product.name} em nova aba`}
              >
                {directSale ? "Garantir minha camiseta" : "Conferir oferta na loja"} <ExternalLink size={18} />
              </OutboundOfferLink>
              <button className="mt-3 flex min-h-11 w-full items-center justify-center gap-2 rounded-lg border border-[var(--line)] text-sm font-bold hover:bg-[var(--sand)]"><Heart size={18} /> Salvar produto</button>
              <p className="mt-4 flex gap-2 text-xs leading-5 text-[var(--muted)]"><ShieldCheck size={17} className="shrink-0 text-[var(--green)]" /> A oferta abre em uma nova aba. O Homem de Fibra permanece aberto para você continuar comparando.</p>
            </div>
          </div>
        </div>
      </section>

      <section className="bg-[var(--sand)] py-16">
        <div className="container-fibra grid gap-6 lg:grid-cols-[1.1fr_.9fr]">
          <article className="rounded-xl border border-[var(--line)] bg-white p-7 md:p-9">
            <p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">Veredito</p>
            <h2 className="mt-3 font-display text-3xl font-black uppercase">Vale a compra?</h2>
            <p className="mt-5 text-lg leading-8 text-[var(--muted)]">{product.verdict}</p>
            <div className="mt-8 grid gap-6 sm:grid-cols-2">
              <div>
                <h3 className="flex items-center gap-2 font-black uppercase text-[var(--green)]"><Check size={19} /> Pontos positivos</h3>
                <ul className="mt-4 space-y-3 text-sm leading-6 text-[var(--muted)]">{product.strengths.map((item) => <li key={item}>• {item}</li>)}</ul>
              </div>
              <div>
                <h3 className="flex items-center gap-2 font-black uppercase text-[var(--danger)]"><AlertTriangle size={19} /> Pontos de atenção</h3>
                <ul className="mt-4 space-y-3 text-sm leading-6 text-[var(--muted)]">{product.attentionPoints.map((item) => <li key={item}>• {item}</li>)}</ul>
              </div>
            </div>
          </article>

          <aside className="rounded-xl border border-[var(--line)] bg-white p-7 md:p-9">
            <h2 className="font-display text-3xl font-black uppercase">Teste de Fibra detalhado</h2>
            <div className="mt-7 space-y-5">
              {product.scores.map((item) => (
                <div key={item.label}>
                  <div className="flex justify-between text-sm font-bold"><span>{item.label}</span><span className="inline-flex items-center gap-1"><Star size={14} className="fill-[var(--copper)] text-[var(--copper)]" /> {item.score.toFixed(1)}</span></div>
                  <div className="mt-2 h-2 overflow-hidden rounded-full bg-[var(--sand-2)]"><div className="h-full bg-[var(--green)]" style={{ width: `${item.score * 10}%` }} /></div>
                  <p className="mt-2 text-xs leading-5 text-[var(--muted)]">{item.explanation}</p>
                </div>
              ))}
            </div>
          </aside>
        </div>
      </section>

      <section className="bg-[var(--sand)] pb-20">
        <div className="container-fibra">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">Pesquisamos para você</p>
              <h2 className="mt-2 font-display text-3xl font-black uppercase">Comparação de preços</h2>
            </div>
            <p className="max-w-md text-sm leading-6 text-[var(--muted)]">Ordenada pelo custo total, incluindo frete quando informado.</p>
          </div>

          <div className="mt-6 overflow-hidden rounded-xl border border-[var(--line)] bg-white">
            <div className="hidden grid-cols-[1.2fr_1fr_1fr_180px] bg-[var(--green)] px-5 py-3 text-xs font-black uppercase tracking-wider text-white md:grid">
              <span>Loja</span><span>Preço + frete</span><span>Última verificação</span><span>Ação</span>
            </div>
            {sortedOffers.map((offer, index) => (
              <div key={offer.id} className="grid gap-3 border-t border-[var(--line)] p-5 first:border-0 md:grid-cols-[1.2fr_1fr_1fr_180px] md:items-center">
                <div className="flex flex-wrap items-center gap-2"><strong>{offer.retailer}</strong>{index === 0 ? <span className="rounded-full bg-[var(--green)] px-2.5 py-1 text-[10px] font-black uppercase tracking-wider text-white">Melhor preço</span> : null}</div>
                <div><strong className="text-lg">{formatCurrency(offer.priceCents + (offer.shippingCents ?? 0))}</strong>{offer.shippingCents === 0 ? <span className="ml-2 text-xs font-bold text-[var(--green)]">Frete grátis</span> : null}</div>
                <span className="text-sm font-medium text-[var(--muted)]">{formatVerifiedRelative(offer.verifiedAt)}</span>
                <OutboundOfferLink
                  offerId={offer.id}
                  productSlug={product.slug}
                  source="price_comparison"
                  campaign={index === 0 ? "best_price_row" : "comparison_row"}
                  className="inline-flex min-h-10 items-center justify-center gap-2 rounded-lg bg-[var(--copper)] px-4 text-xs font-black uppercase tracking-wider text-white hover:bg-[var(--copper-dark)]"
                  ariaLabel={`Conferir ${product.name} na ${offer.retailer} em nova aba`}
                >
                  Ver oferta <ExternalLink size={15} />
                </OutboundOfferLink>
              </div>
            ))}
          </div>
        </div>
      </section>

      {bestOffer ? (
        <StickyOfferBar
          productName={product.name}
          productSlug={product.slug}
          imageUrl={product.imageUrl}
          offerId={bestOffer.id}
          priceCents={bestOffer.priceCents + (bestOffer.shippingCents ?? 0)}
          previousPriceCents={product.previousPriceCents}
          directSale={directSale}
        />
      ) : null}
    </>
  );
}
