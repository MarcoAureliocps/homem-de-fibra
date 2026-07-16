import type { Metadata } from "next";
import { Footer } from "@/components/layout/footer";
import { Header } from "@/components/layout/header";
import { MobileNav } from "@/components/layout/mobile-nav";
import "./globals.css";

export const metadata: Metadata = {
  metadataBase: new URL(process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000"),
  title: { default: "Homem de Fibra — Produtos que cumprem o que prometem", template: "%s | Homem de Fibra" },
  description: "Curadoria de ferramentas, estilo, churrasco, garagem e produtos old school com ofertas verificadas e avaliações diretas.",
  openGraph: { title: "Homem de Fibra", description: "Produtos de verdade. Preços que fazem sentido.", type: "website", locale: "pt_BR" },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="pt-BR"><body><Header /><main className="min-h-[60vh]">{children}</main><Footer /><MobileNav /></body></html>;
}
