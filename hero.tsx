import Image from "next/image";
import Link from "next/link";
import { ArrowRight, BadgeCheck, Star } from "lucide-react";
import { buttonVariants } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export function Hero() {
  return (
    <section className="overflow-hidden bg-[var(--sand)]">
      <div className="container-fibra grid min-h-[590px] items-center gap-10 py-12 lg:grid-cols-[1.05fr_.95fr] lg:py-16">
        <div>
          <span className="inline-flex items-center gap-2 rounded-full border border-[var(--green)]/30 bg-white px-3 py-2 text-xs font-black uppercase tracking-[0.14em] text-[var(--green)]"><BadgeCheck size={16} /> Curadoria independente</span>
          <h1 className="mt-6 max-w-3xl font-display text-5xl font-black uppercase leading-[.92] tracking-[-.02em] text-[var(--charcoal)] sm:text-6xl lg:text-7xl">Produtos de verdade. Preços que fazem sentido.</h1>
          <p className="mt-6 max-w-xl text-lg leading-8 text-[var(--muted)]">Analisamos produtos, comparamos preços e mostramos o que realmente vale a compra — sem falsa urgência e sem recomendar qualquer coisa.</p>
          <div className="mt-8 flex flex-col gap-3 sm:flex-row"><Link href="/ofertas" className={cn(buttonVariants({ size: "lg" }))}>Ver ofertas verificadas <ArrowRight size={18} /></Link><Link href="/categorias" className={cn(buttonVariants({ variant: "outline", size: "lg" }))}>Explorar categorias</Link></div>
          <div className="mt-8 flex flex-wrap gap-x-6 gap-y-3 text-sm font-semibold text-[var(--muted)]"><span>✓ Preços comparados</span><span>✓ Pontos de atenção</span><span>✓ Veredito direto</span></div>
        </div>
        <div className="relative mx-auto aspect-square w-full max-w-[560px]">
          <div className="absolute inset-8 rounded-full border border-[var(--green)]/20" />
          <div className="absolute inset-16 rounded-full border border-black/10" />
          <div className="absolute inset-0 rotate-2 rounded-[2rem] bg-[var(--green)] shadow-2xl shadow-black/15"><Image src="/hero-workbench.svg" alt="Seleção de ferramentas, acessórios e itens de estilo sobre bancada" fill priority className="object-contain p-8" /></div>
          <div className="absolute -bottom-2 -left-3 rounded-xl bg-white p-4 shadow-xl"><p className="flex items-center gap-1 text-[10px] font-black uppercase tracking-wider text-[var(--green)]"><Star size={13} className="fill-[var(--copper)] text-[var(--copper)]" /> Teste de Fibra</p><p className="font-display text-3xl font-black text-[var(--charcoal)]">8,8 <span className="text-sm text-[var(--muted)]">/ 10</span></p><p className="text-xs text-[var(--muted)]">Boa compra</p></div>
        </div>
      </div>
    </section>
  );
}
