export function FiberScore({ score, compact = false }: { score: number; compact?: boolean }) {
  const label = score >= 9 ? "Produto de Fibra" : score >= 7 ? "Boa compra" : score >= 5 ? "Só em promoção" : "Reprovado";
  return <div className="inline-flex items-center gap-2" aria-label={`Teste de Fibra ${score.toFixed(1)} de 10`}><span className={`grid ${compact ? "size-9 text-sm" : "size-12 text-lg"} place-items-center rounded-full bg-[var(--green)] font-black text-white`}>{score.toFixed(1)}</span>{!compact && <span><strong className="block text-xs uppercase tracking-wider text-[var(--green)]">Teste de Fibra</strong><small className="text-[var(--muted)]">{label}</small></span>}</div>;
}
