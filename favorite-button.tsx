"use client";

import { Heart } from "lucide-react";
import { toggleFavorite, useFavoriteIds } from "@/lib/favorites-store";

export function FavoriteButton({ productId }: { productId: string }) {
  const active = useFavoriteIds().includes(productId);
  return <button type="button" onClick={() => toggleFavorite(productId)} aria-label={active ? "Remover dos favoritos" : "Adicionar aos favoritos"} className="grid size-10 place-items-center rounded-full border border-black/10 bg-white text-[var(--charcoal)] shadow-sm transition hover:border-[var(--green)] hover:text-[var(--green)]"><Heart size={19} fill={active ? "currentColor" : "none"} /></button>;
}
