import Image from "next/image";
import Link from "next/link";
import { ExternalLink, Star, Store } from "lucide-react";
import { FavoriteButton } from "@/components/catalog/favorite-button";
import { FiberScore } from "@/components/catalog/fiber-score";
import { OutboundOfferLink } from "@/components/commerce/outbound-offer-link";
import { formatCurrency, formatVerifiedRelative } from "@/lib/utils";
import type { ProductCardData } from "@/types/catalog";

export function ProductCard({ product }: { product: ProductCardData }) {
  const directSale = product.brandName === "Black Bear";

  return (
    <article className="group flex h-full flex-col overflow-hidden rounded-xl border border-[var(--line)] bg-white transition hover:-translate-y-1 hover:border-black/20 hover:shadow-xl hover:shadow-black/5">
      <div className="relative aspect-square overflow-hidden bg-[var(--sand-2)] p-5">
        {product.discountPercentage ? <span className="absolute left-3 top-3 z-10 rounded-md bg-[var(--copper)] px-2.5 py-1 text-xs font-black text-white">-{Math.round(product.discountPercentage)}% OFF</span> : null}
        <div className="absolute right-3 top-3 z-10"><FavoriteButton productId={product.productId} /></div>
        <Link href={`/produto/${product.slug}`} aria-label={`Ver análise de ${product.name}`}>
          <Image src={product.imageUrl} alt={product.name} fill className="object-contain p-7 transition duration-300 group-hover:scale-105" sizes="(max-width:768px) 90vw, 25vw" />
        </Link>
      </div>
      <div className="flex flex-1 flex-col p-5">
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.15em] text-[var(--green)]">{product.categoryName}</p>
            <h3 className="mt-2 min-h-12 text-base font-extrabold leading-6 text-[var(--charcoal)]"><Link href={`/produto/${product.slug}`}>{product.name}</Link></h3>
          </div>
          <FiberScore score={product.fiberScore} compact />
        </div>
        <div className="mt-2 flex items-center gap-1 text-xs font-bold text-[var(--charcoal)]"><Star size={14} className="fill-[var(--copper)] text-[var(--copper)]" /> Nota técnica {product.fiberScore.toFixed(1)}</div>
        <p className="mt-3 line-clamp-2 text-sm leading-6 text-[var(--muted)]">{product.shortDescription}</p>
        <div className="mt-auto pt-5">
          <p className="text-xs text-[var(--muted)]">{product.previousPriceCents ? <>De <span className="line-through">{formatCurrency(product.previousPriceCents)}</span></> : "Melhor preço"}</p>
          <p className="mt-1 font-display text-3xl font-black text-[var(--charcoal)]">{formatCurrency(product.currentPriceCents)}</p>
          <p className="mt-2 flex items-center gap-1.5 text-xs text-[var(--muted)]"><Store size={14} /> {product.retailerName} · {formatVerifiedRelative(product.verifiedAt)}</p>
          <OutboundOfferLink
            offerId={product.offerId}
            productSlug={product.slug}
            source="product_card"
            campaign={directSale ? "black_bear_direct_sale" : "catalog_affiliate"}
            className="mt-4 flex min-h-11 items-center justify-center gap-2 rounded-lg bg-[var(--copper)] px-4 text-xs font-black uppercase tracking-wider text-white transition hover:bg-[var(--copper-dark)]"
            ariaLabel={`${directSale ? "Garantir" : "Conferir oferta de"} ${product.name} em nova aba`}
          >
            {directSale ? "Garantir minha camiseta" : "Conferir oferta"} <ExternalLink size={16} />
          </OutboundOfferLink>
          <Link href={`/produto/${product.slug}`} className="mt-3 block text-center text-xs font-bold text-[var(--muted)] underline-offset-4 hover:text-[var(--charcoal)] hover:underline">Ver análise completa</Link>
        </div>
      </div>
    </article>
  );
}
