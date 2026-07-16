import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { CategoryCard } from "@/components/catalog/category-card";
import { ProductGrid } from "@/components/catalog/product-grid";
import { ContentCard } from "@/components/editorial/content-card";
import { ClubSection } from "@/components/home/club-section";
import { Hero } from "@/components/home/hero";
import { TestSection } from "@/components/home/test-section";
import { TrustBar } from "@/components/home/trust-bar";
import { SectionHeading } from "@/components/section-heading";
import { getCategories, getEditorialContent, getProductCards } from "@/lib/catalog";

export default async function Home() {
  const [categories, products, content] = await Promise.all([getCategories(), getProductCards(), getEditorialContent()]);
  return (
    <>
      <Hero />
      <TrustBar />
      <section className="container-fibra py-20"><SectionHeading eyebrow="Escolha por necessidade" title="Encontre o que você precisa" description="Seis áreas iniciais, com produtos selecionados para resolver problemas reais." href="/categorias" /><div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">{categories.slice(0, 6).map((category) => <CategoryCard key={category.id} category={category} />)}</div></section>
      <section className="bg-[var(--sand)] py-20"><div className="container-fibra"><SectionHeading eyebrow="Preço verificado" title="Ofertas que realmente valem a pena" description="Desconto só entra em destaque quando existe preço anterior e contexto suficiente." href="/ofertas" linkLabel="Ver todas as ofertas" /><ProductGrid products={products.slice(0, 4)} /></div></section>
      <TestSection />
      <section className="container-fibra py-20"><SectionHeading eyebrow="Escolhas da semana" title="Poucas opções. Boas justificativas." description="O objetivo não é criar uma prateleira infinita, mas facilitar a decisão." /><div className="grid gap-5 lg:grid-cols-3">{products.filter((product) => product.featured).slice(0, 3).map((product, index) => <Link key={product.productId} href={`/produto/${product.slug}`} className="group rounded-xl border border-[var(--line)] bg-white p-6 hover:border-[var(--green)]"><span className="font-display text-6xl font-black text-[var(--sand-2)]">0{index + 1}</span><p className="mt-3 text-xs font-black uppercase tracking-wider text-[var(--green)]">{product.categoryName}</p><h3 className="mt-2 font-display text-2xl font-black uppercase leading-7">{product.name}</h3><p className="mt-3 text-sm leading-6 text-[var(--muted)]">{product.shortDescription}</p><span className="mt-6 inline-flex items-center gap-2 text-sm font-black uppercase tracking-wider group-hover:text-[var(--green)]">Ver justificativa <ArrowRight size={17} /></span></Link>)}</div></section>
      <section className="bg-white py-20"><div className="container-fibra"><SectionHeading eyebrow="Conteúdo útil" title="Vale o preço?" description="Guias e comparativos pensados para responder a pergunta que realmente importa antes da compra." href="/guias" /><div className="grid gap-5 md:grid-cols-3">{content.map((item) => <ContentCard key={item.id} content={item} />)}</div></div></section>
      <section className="container-fibra py-20"><div className="relative overflow-hidden rounded-2xl bg-black px-7 py-14 text-white md:px-14"><div className="absolute inset-y-0 right-0 w-1/2 bg-[url('/black-bear-pattern.svg')] bg-cover bg-center opacity-45" /><div className="relative max-w-2xl"><p className="text-xs font-black uppercase tracking-[.25em] text-white/65">Marca própria</p><h2 className="mt-3 font-display text-5xl font-black uppercase leading-none">Black Bear</h2><p className="mt-4 text-lg font-bold uppercase tracking-wider">Força, disciplina e respeito.</p><p className="mt-5 max-w-xl leading-7 text-white/65">A primeira marca própria do ecossistema Homem de Fibra começa pelo universo que já possui identidade, comunidade e história: o jiu-jítsu.</p><Link href="/black-bear" className="mt-7 inline-flex min-h-12 items-center gap-2 rounded-lg bg-[var(--copper)] px-6 text-sm font-black uppercase tracking-wider text-white hover:bg-[var(--copper-dark)]">Conhecer a linha Masters <ArrowRight size={18} /></Link></div></div></section>
      <ClubSection />
    </>
  );
}
