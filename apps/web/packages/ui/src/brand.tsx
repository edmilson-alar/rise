import type { ReactNode } from "react";

/** The Rise app mark (from contracts/tokens/logo/rise-mark.svg; provisional trace of the brand files). */
export function RiseMark({ size = 40, className }: { size?: number; className?: string }) {
  return (
    <svg width={size} height={size} viewBox="0 0 516 516" role="img" aria-label="Rise" className={className}>
      <rect width="516" height="516" rx="72" fill="var(--rise-color-brand-primary)" />
      <g fill="var(--rise-color-brand-ink)">
        <path d="M51 175H131A48.5 48.5 0 0 1 131 272H98L160 210H51Z" />
        <path d="M51 272H98L178 335H51Z" />
        <circle cx="211" cy="192" r="17" />
        <rect x="198" y="224" width="26" height="111" />
        <text x="238" y="335" fontFamily="Selawik, 'Segoe UI', sans-serif" fontSize="152" fontWeight="600" letterSpacing="-4">
          se
        </text>
      </g>
    </svg>
  );
}

/** The brand pattern: thin concentric rounded squares on ink. Sign-in only (visual-language §1). */
export function BrandPattern({ className }: { className?: string }) {
  const rings = Array.from({ length: 34 }, (_, i) => i);
  return (
    <svg aria-hidden className={className} preserveAspectRatio="xMidYMid slice" viewBox="0 0 800 1000">
      <rect width="800" height="1000" fill="var(--rise-color-brand-ink)" />
      {rings.map((i) => {
        const w = 120 + i * 28;
        const h = 100 + i * 28;
        return (
          <rect
            key={i}
            x={400 - w / 2}
            y={560 - h / 2}
            width={w}
            height={h}
            rx={28 + i * 4}
            fill="none"
            stroke="var(--rise-color-brand-pattern)"
            strokeOpacity={Math.max(0.2, 1 - i / 34)}
            strokeWidth="1"
          />
        );
      })}
    </svg>
  );
}

/** Sign-in frame: ink brand panel on the left, the form in a 400 px column on the right. */
export function AuthFrame({
  product,
  subtitle,
  children,
  footer,
}: {
  product: string;
  subtitle: string;
  children: ReactNode;
  footer?: ReactNode;
}) {
  return (
    <div className="flex min-h-screen bg-page">
      <aside className="relative hidden w-[38%] max-w-[560px] overflow-hidden lg:block">
        <BrandPattern className="absolute inset-0 size-full" />
        <div className="relative flex h-full flex-col justify-between p-12">
          <RiseMark size={72} />
          <div>
            <p className="text-display leading-tight font-semibold text-white">{product}</p>
            <p className="mt-2 text-body text-line">{subtitle}</p>
          </div>
        </div>
      </aside>
      <main className="flex flex-1 flex-col">
        <div className="flex items-center gap-3 px-8 pt-8 lg:hidden">
          <RiseMark size={36} />
          <span className="text-headline font-semibold">{product}</span>
        </div>
        <div className="flex flex-1 items-center px-8 py-12 lg:px-20">
          <div className="w-full max-w-[400px]">{children}</div>
        </div>
        {footer && <div className="px-8 pb-8 lg:px-20">{footer}</div>}
      </main>
    </div>
  );
}
