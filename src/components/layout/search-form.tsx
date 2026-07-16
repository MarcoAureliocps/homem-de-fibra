import { Search } from "lucide-react";

export function SearchForm({ compact = false }: { compact?: boolean }) {
  return (
    <form action="/busca" className="relative w-full" role="search">
      <label htmlFor={compact ? "mobile-search" : "desktop-search"} className="sr-only">Buscar produtos</label>
      <input id={compact ? "mobile-search" : "desktop-search"} name="q" placeholder="O que você está procurando?" className="h-12 w-full rounded-lg border border-[var(--line)] bg-white pl-4 pr-12 text-sm outline-none transition placeholder:text-[var(--muted)] focus:border-[var(--green)] focus:ring-2 focus:ring-[var(--green)]/15" />
      <button aria-label="Buscar" className="absolute right-1.5 top-1.5 grid size-9 place-items-center rounded-md bg-[var(--green)] text-white transition hover:bg-[var(--green)]"><Search size={18} /></button>
    </form>
  );
}
