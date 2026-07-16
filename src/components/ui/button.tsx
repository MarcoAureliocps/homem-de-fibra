import type { ButtonHTMLAttributes } from "react";
import { cva, type VariantProps } from "class-variance-authority";
import { cn } from "@/lib/utils";

export const buttonVariants = cva(
  "inline-flex min-h-11 items-center justify-center gap-2 rounded-lg px-5 py-2.5 text-sm font-extrabold uppercase tracking-[0.08em] transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[var(--green)] focus-visible:ring-offset-2 disabled:pointer-events-none disabled:opacity-50",
  {
    variants: {
      variant: {
        primary: "bg-[var(--copper)] text-white hover:bg-[var(--copper-dark)]",
        dark: "bg-[var(--charcoal)] text-white hover:bg-black",
        outline: "border border-[var(--line)] bg-white text-[var(--charcoal)] hover:border-[var(--green)] hover:text-[var(--green)]",
        ghost: "text-[var(--charcoal)] hover:bg-black/5",
      },
      size: { default: "", sm: "min-h-9 px-3 text-xs", lg: "min-h-13 px-7 text-base" },
    },
    defaultVariants: { variant: "primary", size: "default" },
  },
);

export type ButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & VariantProps<typeof buttonVariants>;

export function Button({ className, variant, size, ...props }: ButtonProps) {
  return <button className={cn(buttonVariants({ variant, size }), className)} {...props} />;
}
