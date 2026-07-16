import type { Metadata } from "next";
import { ProductGrid } from "@/components/catalog/product-grid";
import { searchCatalog } from "@/lib/catalog";
export const metadata: Metadata = { title: "Busca" };
export default async function SearchPage({ searchParams }: { searchParams: Promise<{ q?: string }> }) { const { q = "" } = await searchParams; const products = await searchCatalog(q); return <div className="container-fibra py-12"><p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">Busca</p><h1 className="mt-3 font-display text-4xl font-black uppercase">{q ? `Resultados para “${q}”` : "Encontre um produto"}</h1><p className="mt-3 mb-8 text-sm text-[var(--muted)]">{q ? `${products.length} produtos encontrados.` : "Use o campo de busca no topo da página."}</p><ProductGrid products={products} /></div>; }
