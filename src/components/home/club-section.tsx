import { BellRing, CheckCircle2, MessageCircleMore } from "lucide-react";

export function ClubSection() {
  return (
    <section id="clube" className="container-fibra py-20">
      <div className="overflow-hidden rounded-2xl bg-[var(--green)] text-white">
        <div className="grid gap-8 p-7 md:grid-cols-[1fr_1.1fr] md:p-12">
          <div>
            <BellRing size={34} className="text-white" />
            <h2 className="mt-5 font-display text-4xl font-black uppercase leading-none">Faça parte do Clube Homem de Fibra.</h2>
            <p className="mt-4 max-w-lg leading-7 text-white/75">Receba alertas de ferramentas e equipamentos premium com descontos históricos de até 50% diretamente no seu WhatsApp.</p>
            <div className="mt-5 flex flex-wrap gap-4 text-sm font-semibold text-white/85">
              <span className="flex gap-2"><CheckCircle2 size={17} /> Gratuito</span>
              <span className="flex gap-2"><MessageCircleMore size={17} /> E-mail e WhatsApp</span>
              <span className="flex gap-2"><CheckCircle2 size={17} /> Cancele quando quiser</span>
            </div>
          </div>
          <form className="rounded-xl bg-white p-5 text-[var(--charcoal)] md:p-6">
            <div className="grid gap-4 sm:grid-cols-2">
              <label className="text-xs font-black uppercase tracking-wider">Nome<input className="form-input mt-2" placeholder="Como podemos chamar você?" /></label>
              <label className="text-xs font-black uppercase tracking-wider">WhatsApp<input className="form-input mt-2" type="tel" placeholder="(11) 99999-9999" /></label>
            </div>
            <label className="mt-4 block text-xs font-black uppercase tracking-wider">E-mail<input className="form-input mt-2" type="email" placeholder="voce@email.com" /></label>
            <label className="mt-4 block text-xs font-black uppercase tracking-wider">Interesse principal<select className="form-input mt-2"><option>Oficina e ferramentas</option><option>Garagem</option><option>Churrasco</option><option>Estilo</option><option>Barbearia</option><option>Força e disciplina</option></select></label>
            <label className="mt-4 flex items-start gap-2 text-xs leading-5 text-[var(--muted)]"><input type="checkbox" className="mt-1" /> Aceito receber alertas de preço e ofertas selecionadas por e-mail e WhatsApp. Posso cancelar quando quiser.</label>
            <button type="button" className="mt-5 min-h-12 w-full rounded-lg bg-[var(--green)] px-5 text-sm font-black uppercase tracking-wider text-white hover:brightness-90">Quero receber alertas históricos</button>
            <p className="mt-3 text-[11px] leading-5 text-[var(--muted)]">Protótipo: o envio real será ativado após configurar Supabase, Resend e o provedor oficial de WhatsApp.</p>
          </form>
        </div>
      </div>
    </section>
  );
}
