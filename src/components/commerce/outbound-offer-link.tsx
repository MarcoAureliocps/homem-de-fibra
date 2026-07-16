import Link from "next/link";
import type { ReactNode } from "react";
import { cn } from "@/lib/utils";

export function OutboundOfferLink({
  offerId,
  productSlug,
  source,
  campaign,
  className,
  children,
  ariaLabel,
}: {
  offerId: string;
  productSlug: string;
  source: string;
  campaign?: string;
  className?: string;
  children: ReactNode;
  ariaLabel?: string;
}) {
  const query = new URLSearchParams({ product: productSlug, source });
  if (campaign) query.set("campaign", campaign);

  return (
    <Link
      href={`/go/${offerId}?${query.toString()}`}
      target="_blank"
      rel="sponsored noopener noreferrer"
      className={cn(className)}
      aria-label={ariaLabel}
      data-outbound-offer={offerId}
    >
      {children}
    </Link>
  );
}
