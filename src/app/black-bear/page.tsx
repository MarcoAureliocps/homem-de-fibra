import Image from "next/image";
import { ExternalLink } from "lucide-react";
import { OutboundOfferLink } from "@/components/commerce/outbound-offer-link";
import { getProductCards } from "@/lib/catalog";

export default async function BlackBearPage() {
  const product = (await getProductCards()).find((item) => item.brandName === "Black Bear");

  return (
    <>
      <section className="relative min-h-[620px] overflow-hidden bg-black text-white">
        <div className="absolute inset-0 bg-[url('/black-bear-pattern.svg')] bg-cover bg-center opacity-55" />
        <div className="container-fibra relative grid min-h-[620px] items-center gap-8 py-16 lg:grid-cols-2">
          <div>
            <p className="text-xs font-black uppercase tracking-[.25em] text-white/65">Black Bear · Linha Masters</p>
            <h1 className="mt-4 font-display text-6xl font-black uppercase leading-[.88] md:text-8xl">Fibra antiga.<br /><span className="text-white">Fogo vivo.</span></h1>
            <p className="mt-6 max-w-xl text-lg leading-8 text-white/65">Uma coleção para quem acumulou responsabilidades, cicatrizes e experiência sem abandonar a vontade de aprender.</p>
            {product ? (
              <OutboundOfferLink
                offerId={product.offerId}
                productSlug={product.slug}
                source="black_bear_landing"
                campaign="black_bear_direct_sale"
                className="mt-8 inline-flex min-h-13 items-center gap-2 rounded-lg bg-[var(--copper)] px-6 text-sm font-black uppercase tracking-wider text-white hover:bg-[var(--copper-dark)]"
                ariaLabel={`Garantir ${product.name} em nova aba`}
              >
                Garantir minha camiseta <ExternalLink size={18} />
              </OutboundOfferLink>
            ) : null}
          </div>
          <div className="relative mx-auto aspect-square w-full max-w-[520px]">{product && <Image src={product.imageUrl} alt={product.name} fill className="object-contain drop-shadow-2xl" />}</div>
        </div>
      </section>
      <section className="bg-[var(--sand)] py-20">
        <div className="container-fibra grid gap-8 md:grid-cols-3">{[["01", "Respeito", "O tatame revela mais do que técnica. Revela caráter."], ["02", "Constância", "A vida muda, o corpo muda, mas o compromisso permanece."], ["03", "História", "Cada treino carrega o peso de quem veio antes."]].map(([number, title, text]) => <article key={number} className="border-t-4 border-[var(--green)] pt-6"><span className="font-display text-5xl font-black text-[var(--sand-2)]">{number}</span><h2 className="mt-3 font-display text-3xl font-black uppercase">{title}</h2><p className="mt-3 leading-7 text-[var(--muted)]">{text}</p></article>)}</div>
      </section>
    </>
  );
}
