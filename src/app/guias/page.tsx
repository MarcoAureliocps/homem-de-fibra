import type { Metadata } from "next";
import { ContentCard } from "@/components/editorial/content-card";
import { getEditorialContent } from "@/lib/catalog";
export const metadata: Metadata = { title: "Guias e comparativos" };
export default async function GuidesPage() { const content = await getEditorialContent(); return <><header className="page-hero"><div className="container-fibra"><p className="text-xs font-black uppercase tracking-[.2em] text-[var(--green)]">Conteúdo editorial</p><h1 className="mt-3">Guias e comparativos</h1><p className="mt-5 max-w-2xl text-lg leading-8 text-[var(--muted)]">Respostas diretas para escolher melhor, entender limitações e reconhecer quando uma oferta realmente vale a pena.</p></div></header><div className="container-fibra grid gap-5 py-14 md:grid-cols-2 lg:grid-cols-3">{content.map((item) => <ContentCard key={item.id} content={item} />)}</div></>; }
