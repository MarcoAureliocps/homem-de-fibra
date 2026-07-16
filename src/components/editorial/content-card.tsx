import Link from "next/link";
import { ArrowUpRight, Clock3 } from "lucide-react";
import type { EditorialContent } from "@/types/catalog";

export function ContentCard({ content }: { content: EditorialContent }) {
  return <article className="group flex min-h-64 flex-col rounded-xl border border-[var(--line)] bg-white p-6 transition hover:-translate-y-1 hover:shadow-lg"><p className="text-xs font-black uppercase tracking-[.15em] text-[var(--green)]">{content.category}</p><h3 className="mt-4 font-display text-2xl font-black uppercase leading-7 text-[var(--charcoal)]">{content.title}</h3><p className="mt-4 text-sm leading-6 text-[var(--muted)]">{content.excerpt}</p><div className="mt-auto flex items-center justify-between pt-6"><span className="flex items-center gap-1.5 text-xs text-[var(--muted)]"><Clock3 size={15} /> {content.readingTime}</span><Link href={`/guias/${content.slug}`} className="grid size-10 place-items-center rounded-full bg-[var(--sand)] text-[var(--charcoal)] group-hover:bg-[var(--green)] group-hover:text-white" aria-label={`Ler ${content.title}`}><ArrowUpRight size={18} /></Link></div></article>;
}
