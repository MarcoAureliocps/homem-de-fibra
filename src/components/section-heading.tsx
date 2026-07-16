import Link from "next/link";
import { ArrowRight } from "lucide-react";

export function SectionHeading({ eyebrow, title, description, href, linkLabel = "Ver tudo" }: { eyebrow?: string; title: string; description?: string; href?: string; linkLabel?: string }) {
  return <div className="mb-8 flex flex-col gap-4 md:flex-row md:items-end md:justify-between"><div>{eyebrow && <p className="text-xs font-black uppercase tracking-[0.2em] text-[var(--green)]">{eyebrow}</p>}<h2 className="mt-2 font-display text-3xl font-black uppercase leading-none tracking-wide text-[var(--charcoal)] md:text-4xl">{title}</h2>{description && <p className="mt-3 max-w-2xl text-sm leading-6 text-[var(--muted)] md:text-base">{description}</p>}</div>{href && <Link href={href} className="inline-flex items-center gap-2 text-sm font-black uppercase tracking-wider text-[var(--charcoal)] hover:text-[var(--green)]">{linkLabel} <ArrowRight size={17} /></Link>}</div>;
}
