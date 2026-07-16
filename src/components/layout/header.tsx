import Link from "next/link";
import { Heart, Menu, ShieldCheck, Tag, UserRound } from "lucide-react";
import { Logo } from "@/components/brand/logo";
import { SearchForm } from "@/components/layout/search-form";

export function Header() {
  return (
    <header className="sticky top-0 z-50 border-b border-black/10 bg-[var(--sand)]/95 backdrop-blur">
      <div className="hidden bg-[var(--charcoal)] text-white md:block">
        <div className="container-fibra flex h-9 items-center justify-between text-xs">
          <p className="flex items-center gap-2 text-white/75"><ShieldCheck size={14} /> Ofertas verificadas e produtos selecionados com independência.</p>
          <nav className="flex gap-5 text-white/70"><Link href="/como-avaliamos" className="hover:text-white">Como avaliamos</Link><Link href="/transparencia" className="hover:text-white">Transparência</Link><Link href="/admin" className="hover:text-white">Painel demo</Link></nav>
        </div>
      </div>
      <div className="container-fibra flex h-20 items-center gap-4">
        <button className="grid size-11 place-items-center md:hidden" aria-label="Abrir menu"><Menu /></button>
        <Logo className="shrink-0" />
        <div className="hidden flex-1 px-5 lg:block"><SearchForm /></div>
        <nav className="ml-auto hidden items-center gap-1 md:flex">
          <Link href="/categorias" className="nav-link">Categorias</Link>
          <Link href="/ofertas" className="nav-link flex items-center gap-2"><Tag size={17} /> Ofertas</Link>
          <Link href="/guias" className="nav-link">Guias</Link>
          <Link href="/black-bear" className="nav-link">Black Bear</Link>
          <Link href="/favoritos" aria-label="Favoritos" className="icon-link"><Heart size={20} /></Link>
          <Link href="/entrar" aria-label="Entrar" className="icon-link"><UserRound size={20} /></Link>
        </nav>
      </div>
      <div className="container-fibra pb-3 lg:hidden"><SearchForm compact /></div>
    </header>
  );
}
