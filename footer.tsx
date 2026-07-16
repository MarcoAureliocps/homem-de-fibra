import Link from "next/link";
import { Camera, Mail, MessageCircleMore, Video } from "lucide-react";
import { Logo } from "@/components/brand/logo";

const groups = [
  { title: "Homem de Fibra", links: [["Nossa missão", "/sobre"], ["Como avaliamos", "/como-avaliamos"], ["Transparência", "/transparencia"]] },
  { title: "Descobrir", links: [["Ofertas", "/ofertas"], ["Categorias", "/categorias"], ["Guias", "/guias"], ["Black Bear", "/black-bear"]] },
  { title: "Sua conta", links: [["Favoritos", "/favoritos"], ["Alertas de preço", "/entrar"], ["Clube Homem de Fibra", "/#clube"]] },
];

export function Footer() {
  return (
    <footer className="mt-24 bg-[var(--charcoal)] text-white">
      <div className="container-fibra border-b border-white/10 py-10">
        <div className="grid gap-6 rounded-xl border border-white/10 bg-white/5 p-6 lg:grid-cols-[1fr_1.15fr] lg:items-center">
          <div>
            <p className="flex items-center gap-2 text-xs font-black uppercase tracking-[.2em] text-white/70"><MessageCircleMore size={17} /> Clube Homem de Fibra</p>
            <h2 className="mt-3 font-display text-3xl font-black uppercase">Descontos históricos direto no WhatsApp.</h2>
            <p className="mt-3 max-w-xl text-sm leading-6 text-white/65">Receba alertas de ferramentas e equipamentos premium com descontos de até 50%, sem promoção inventada.</p>
          </div>
          <form className="grid gap-3 sm:grid-cols-[1fr_1fr_auto]">
            <label className="sr-only" htmlFor="footer-email">E-mail</label><input id="footer-email" className="min-h-12 rounded-lg border border-white/15 bg-white px-4 text-sm text-[var(--charcoal)] outline-none focus:ring-2 focus:ring-white/40" type="email" placeholder="Seu melhor e-mail" />
            <label className="sr-only" htmlFor="footer-whatsapp">WhatsApp</label><input id="footer-whatsapp" className="min-h-12 rounded-lg border border-white/15 bg-white px-4 text-sm text-[var(--charcoal)] outline-none focus:ring-2 focus:ring-white/40" type="tel" placeholder="Seu WhatsApp" />
            <button type="button" className="min-h-12 rounded-lg bg-[var(--green)] px-5 text-xs font-black uppercase tracking-wider text-white hover:brightness-110">Receber alertas</button>
          </form>
        </div>
      </div>
      <div className="container-fibra grid gap-10 py-14 md:grid-cols-[1.4fr_2fr]">
        <div><Logo inverse /><p className="mt-6 max-w-md text-sm leading-7 text-white/65">Não mostramos tudo. Mostramos o que merece sua atenção: produtos úteis, ofertas verificadas e análises que respeitam seu dinheiro.</p><div className="mt-6 flex gap-2"><a className="social-link" href="#" aria-label="Instagram"><Camera size={19} /></a><a className="social-link" href="#" aria-label="YouTube"><Video size={19} /></a><a className="social-link" href="mailto:contato@homemdefibra.com.br" aria-label="E-mail"><Mail size={19} /></a></div></div>
        <div className="grid gap-8 sm:grid-cols-3">{groups.map((group) => <div key={group.title}><h3 className="font-display text-lg uppercase tracking-wider">{group.title}</h3><ul className="mt-4 space-y-3 text-sm text-white/65">{group.links.map(([label, href]) => <li key={label}><Link href={href} className="hover:text-white">{label}</Link></li>)}</ul></div>)}</div>
      </div>
      <div className="border-t border-white/10"><div className="container-fibra flex flex-col gap-4 py-6 text-xs leading-5 text-white/50 md:flex-row md:items-center md:justify-between"><p>Alguns links podem gerar comissão sem alterar o preço pago. Parcerias não compram avaliações positivas.</p><p>© 2026 Homem de Fibra. Protótipo de desenvolvimento.</p></div></div>
    </footer>
  );
}
