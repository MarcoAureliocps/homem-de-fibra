import type { Metadata } from "next";
import { CategoryCard } from "@/components/catalog/category-card";
import { getCategories } from "@/lib/catalog";
export const metadata: Metadata = { title: "Categorias" };
export default async function CategoriesPage() { const categories = await getCategories(); return <><header className="page-hero"><div className="container-fibra"><p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">Catálogo inicial</p><h1 className="mt-3">Categorias</h1><p className="mt-5 max-w-2xl text-lg leading-8 text-[var(--muted)]">Produtos organizados pelo problema que resolvem, não por uma lista confusa de departamentos.</p></div></header><div className="container-fibra grid gap-5 py-14 sm:grid-cols-2 lg:grid-cols-3">{categories.map((category) => <CategoryCard key={category.id} category={category} />)}</div></>; }
