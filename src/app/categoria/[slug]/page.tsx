import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ProductGrid } from "@/components/catalog/product-grid";
import { getCategories, getProductsByCategory } from "@/lib/catalog";

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> { const { slug } = await params; const categories = await getCategories(); const category = categories.find((item) => item.slug === slug); return { title: category?.name ?? "Categoria" }; }
export default async function CategoryPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const categories = await getCategories();
  const category = categories.find((item) => item.slug === slug);
  if (!category) notFound();
  const products = await getProductsByCategory(slug);
  return <><header className="page-hero"><div className="container-fibra"><p className="text-xs font-bold text-[var(--muted)]"><Link href="/">Início</Link> / <Link href="/categorias">Categorias</Link> / {category.name}</p><h1 className="mt-5">{category.name}</h1><p className="mt-5 max-w-2xl text-lg leading-8 text-[var(--muted)]">{category.description}</p></div></header><div className="container-fibra grid gap-8 py-12 lg:grid-cols-[240px_1fr]"><aside className="h-fit rounded-xl border border-[var(--line)] bg-white p-5"><h2 className="font-display text-xl font-black uppercase">Filtros</h2>{["Faixa de preço", "Marca", "Nota de Fibra", "Loja", "Frete grátis"].map((filter) => <button key={filter} className="flex min-h-12 w-full items-center justify-between border-b border-[var(--line)] text-left text-sm font-bold last:border-0">{filter}<span>+</span></button>)}</aside><div><div className="mb-6 flex items-center justify-between"><p className="text-sm text-[var(--muted)]">{products.length} produtos encontrados</p><select className="form-input max-w-52"><option>Mais recomendados</option><option>Menor preço</option><option>Maior desconto</option></select></div><ProductGrid products={products} /></div></div></>;
}
