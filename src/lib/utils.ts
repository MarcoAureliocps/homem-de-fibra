import { clsx, type ClassValue } from "clsx";
import { twMerge } from "tailwind-merge";

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}

export function formatCurrency(valueInCents?: number | null) {
  if (valueInCents === null || valueInCents === undefined) return "—";
  return new Intl.NumberFormat("pt-BR", {
    style: "currency",
    currency: "BRL",
  }).format(valueInCents / 100);
}

export function formatVerifiedAt(value: string) {
  const date = new Date(value);
  return new Intl.DateTimeFormat("pt-BR", {
    day: "2-digit",
    month: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
  }).format(date);
}

export function formatVerifiedRelative(value: string, referenceDate = new Date()) {
  const date = new Date(value);
  const elapsedMs = Math.max(0, referenceDate.getTime() - date.getTime());
  const minutes = Math.floor(elapsedMs / 60_000);

  if (minutes < 1) return "Verificado agora";
  if (minutes < 60) return `Verificado há ${minutes} min`;

  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `Verificado há ${hours} ${hours === 1 ? "hora" : "horas"}`;

  const days = Math.floor(hours / 24);
  if (days < 7) return `Verificado há ${days} ${days === 1 ? "dia" : "dias"}`;

  return `Verificado em ${formatVerifiedAt(value)}`;
}

export function slugify(value: string) {
  return value
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/(^-|-$)/g, "");
}
