"use client";

import Image from "next/image";
import { ExternalLink } from "lucide-react";
import { useEffect, useState } from "react";
import { OutboundOfferLink } from "@/components/commerce/outbound-offer-link";
import { formatCurrency } from "@/lib/utils";

export function StickyOfferBar({
  productName,
  productSlug,
  imageUrl,
  offerId,
  priceCents,
  previousPriceCents,
  directSale = false,
}: {
  productName: string;
  productSlug: string;
  imageUrl: string;
  offerId: string;
  priceCents: number;
  previousPriceCents?: number;
  directSale?: boolean;
}) {
  const [visible, setVisible] = useState(false);
  const discount = previousPriceCents && previousPriceCents > priceCents
    ? Math.round((1 - priceCents / previousPriceCents) * 100)
    : 0;

  useEffect(() => {
    const onScroll = () => setVisible(window.scrollY > Math.min(window.innerHeight * 0.7, 560));
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  return (
    <div
      className={`fixed inset-x-0 bottom-16 z-40 border-t border-black/10 bg-white/97 px-3 py-2 shadow-[0_-10px_30px_rgba(0,0,0,.12)] backdrop-blur transition duration-200 md:hidden ${visible ? "translate-y-0 opacity-100" : "pointer-events-none translate-y-full opacity-0"}`}
      aria-hidden={!visible}
    >
      <div className="mx-auto flex max-w-xl items-center gap-3">
        <div className="relative size-12 shrink-0 overflow-hidden rounded-lg bg-[var(--sand)]">
          <Image src={imageUrl} alt="" fill className="object-contain p-1.5" sizes="48px" />
        </div>
        <div className="min-w-0 flex-1">
          <p className="truncate text-[11px] font-bold text-[var(--muted)]">{productName}</p>
          {previousPriceCents ? <p className="text-[10px] text-[var(--muted)] line-through">{formatCurrency(previousPriceCents)}</p> : null}
          <div className="flex items-center gap-2"><p className="font-display text-xl font-black text-[var(--charcoal)]">{formatCurrency(priceCents)}</p>{discount > 0 ? <span className="rounded bg-[var(--copper)] px-1.5 py-0.5 text-[9px] font-black text-white">-{discount}%</span> : null}</div>
        </div>
        <OutboundOfferLink
          offerId={offerId}
          productSlug={productSlug}
          source="sticky_mobile"
          campaign={directSale ? "black_bear_direct_sale" : "affiliate_sticky"}
          className="inline-flex min-h-12 shrink-0 items-center justify-center gap-1.5 rounded-lg bg-[var(--copper)] px-4 text-[11px] font-black uppercase tracking-wide text-white hover:bg-[var(--copper-dark)]"
          ariaLabel={`${directSale ? "Garantir" : "Conferir oferta de"} ${productName} em nova aba`}
        >
          {directSale ? "Garantir" : "Conferir"} <ExternalLink size={15} />
        </OutboundOfferLink>
      </div>
    </div>
  );
}
