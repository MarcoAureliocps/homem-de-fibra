import Link from "next/link";
import { ArrowRight, Check, Star } from "lucide-react";

const criteria = [["Resistência", 92], ["Utilidade", 90], ["Acabamento", 85], ["Garantia", 80], ["Custo-benefício", 91]] as const;

export function TestSection() {
  return (
    <section className="border-y border-[var(--line)] bg-white py-20">
      <div className="container-fibra grid gap-12 lg:grid-cols-[.9fr_1.1fr] lg:items-center">
        <div>
          <p className="text-xs font-black uppercase tracking-[0.2em] text-[var(--green)]">Nosso método</p>
          <h2 className="mt-3 font-display text-4xl font-black uppercase leading-none tracking-wide md:text-5xl">Não olhamos apenas para o preço.</h2>
          <p className="mt-5 max-w-xl leading-7 text-[var(--muted)]">Um produto barato que quebra cedo custa caro. Cada recomendação considera o uso real, a construção, as limitações e a faixa de preço em que a compra faz sentido.</p>
          <ul className="mt-6 grid gap-3 text-sm text-[var(--muted)] sm:grid-cols-2">{["Veredito sem enrolação", "Limitações visíveis", "Faixa de preço recomendada", "Critérios por categoria"].map((item) => <li className="flex items-center gap-2" key={item}><Check className="text-[var(--green)]" size={17} />{item}</li>)}</ul>
          <Link href="/como-avaliamos" className="mt-8 inline-flex items-center gap-2 font-black uppercase tracking-wider text-[var(--charcoal)] hover:text-[var(--green)]">Entenda o Teste de Fibra <ArrowRight size={18} /></Link>
        </div>
        <div className="rounded-2xl border border-[var(--line)] bg-[var(--sand)] p-6 md:p-8">
          <div className="flex items-center gap-5"><div className="grid size-24 shrink-0 place-items-center rounded-full border-8 border-[var(--green)] font-display text-4xl font-black">8,8</div><div><p className="flex items-center gap-1 text-xs font-black uppercase tracking-[.2em] text-[var(--green)]"><Star size={14} className="fill-[var(--copper)] text-[var(--copper)]" /> Teste de Fibra</p><h3 className="mt-2 font-display text-3xl font-black uppercase">Aprovado</h3><p className="mt-1 text-sm text-[var(--muted)]">Exemplo de avaliação de produto.</p></div></div>
          <div className="mt-8 space-y-4">{criteria.map(([label, value]) => <div key={label}><div className="mb-2 flex justify-between text-xs font-bold"><span>{label}</span><span className="inline-flex items-center gap-1"><Star size={12} className="fill-[var(--copper)] text-[var(--copper)]" /> {(value / 10).toFixed(1)}</span></div><div className="h-2 overflow-hidden rounded-full bg-white"><div className="h-full rounded-full bg-[var(--green)]" style={{ width: `${value}%` }} /></div></div>)}</div>
        </div>
      </div>
    </section>
  );
}
