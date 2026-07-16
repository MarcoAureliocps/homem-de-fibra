import Link from "next/link";
import { Grid2X2, Heart, Home, Tag, UserRound } from "lucide-react";

const items = [
  { href: "/", label: "Início", icon: Home },
  { href: "/categorias", label: "Categorias", icon: Grid2X2 },
  { href: "/ofertas", label: "Ofertas", icon: Tag },
  { href: "/favoritos", label: "Favoritos", icon: Heart },
  { href: "/entrar", label: "Perfil", icon: UserRound },
];

export function MobileNav() {
  return <nav className="fixed inset-x-0 bottom-0 z-50 grid grid-cols-5 border-t border-black/10 bg-white/95 px-1 pb-[env(safe-area-inset-bottom)] backdrop-blur md:hidden">{items.map(({ href, label, icon: Icon }) => <Link key={href} href={href} className="flex min-h-16 flex-col items-center justify-center gap-1 text-[10px] font-bold text-[var(--muted)] hover:text-[var(--green)]"><Icon size={19} />{label}</Link>)}</nav>;
}
