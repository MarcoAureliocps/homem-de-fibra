import Link from "next/link";
import { cn } from "@/lib/utils";

export function Logo({ compact = false, inverse = false, className }: { compact?: boolean; inverse?: boolean; className?: string }) {
  return (
    <Link href="/" className={cn("group inline-flex items-center gap-3", className)} aria-label="Homem de Fibra — início">
      <span className={cn("grid size-11 place-items-center border-2 font-black tracking-[-0.1em] transition group-hover:rotate-[-2deg]", inverse ? "border-white text-white" : "border-[var(--charcoal)] text-[var(--charcoal)]")}>HF</span>
      {!compact && (
        <span className="leading-none">
          <strong className={cn("block font-display text-xl uppercase tracking-[0.08em]", inverse ? "text-white" : "text-[var(--charcoal)]")}>Homem de Fibra</strong>
          <small className={cn("mt-1 block text-[9px] font-bold uppercase tracking-[0.18em]", inverse ? "text-white/60" : "text-[var(--muted)]")}>Produtos que cumprem o que prometem</small>
        </span>
      )}
    </Link>
  );
}
