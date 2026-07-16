import Image from "next/image";
import Link from "next/link";
import { ArrowUpRight } from "lucide-react";
import type { Category } from "@/types/catalog";

export function CategoryCard({ category }: { category: Category }) {
  return <Link href={`/categoria/${category.slug}`} className="group relative min-h-64 overflow-hidden rounded-xl border border-[var(--line)] bg-white text-[var(--charcoal)] shadow-sm"><Image src={category.image ?? "/categories/placeholder.svg"} alt="" fill className="object-cover opacity-35 transition duration-500 group-hover:scale-105 group-hover:opacity-45" sizes="(max-width:768px) 50vw, 33vw" /><div className="absolute inset-0 bg-gradient-to-t from-white via-white/70 to-transparent" /><div className="absolute inset-x-0 bottom-0 p-5"><div className="flex items-end justify-between gap-4"><div><h3 className="font-display text-2xl font-black uppercase tracking-wide">{category.name}</h3><p className="mt-1 max-w-xs text-sm leading-5 text-[var(--muted)]">{category.description}</p></div><span className="grid size-10 shrink-0 place-items-center rounded-full bg-[var(--green)] text-white transition group-hover:scale-105"><ArrowUpRight size={19} /></span></div></div></Link>;
}
