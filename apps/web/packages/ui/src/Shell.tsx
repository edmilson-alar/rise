import { Slot } from "@radix-ui/react-slot";
import type { ReactNode } from "react";

import { RiseMark } from "./brand";
import { cn } from "./cn";

/**
 * Console frame for the Merchant Portal and Rise Admin: left navigation on sunken,
 * content on white (visual-language §6). `density="compact"` is the admin console.
 */
export function Shell({
  product,
  navLabel,
  top,
  nav,
  account,
  header,
  children,
  density = "comfortable",
}: {
  product: string;
  navLabel: string;
  /** Above the navigation, for example the store switcher. */
  top?: ReactNode;
  nav: ReactNode;
  /** Bottom of the navigation: the signed-in user. */
  account?: ReactNode;
  /** Right side of the top bar. */
  header?: ReactNode;
  children: ReactNode;
  density?: "comfortable" | "compact";
}) {
  return (
    <div className="flex min-h-screen bg-page text-ink">
      <aside
        className={cn(
          "sticky top-0 flex h-screen shrink-0 flex-col border-r border-line bg-sunken",
          density === "compact" ? "w-56" : "w-60",
        )}
      >
        <div className="flex h-14 items-center gap-2.5 px-4">
          <RiseMark size={28} />
          <span className="text-body font-semibold">{product}</span>
        </div>
        {top && <div className="px-3 pb-3">{top}</div>}
        <nav aria-label={navLabel} className="flex-1 overflow-y-auto px-2 pb-4">
          {nav}
        </nav>
        {account && <div className="border-t border-line p-3">{account}</div>}
      </aside>
      <div className="flex min-w-0 flex-1 flex-col">
        {header && (
          <header className="flex h-14 items-center justify-end gap-3 border-b border-line px-8">{header}</header>
        )}
        <main className="w-full max-w-[1120px] flex-1 px-8 py-6">{children}</main>
      </div>
    </div>
  );
}

export function NavGroup({ label, children }: { label?: string; children: ReactNode }) {
  return (
    <div className="mt-4 first:mt-1">
      {label && <p className="px-2 pb-1 text-caption font-semibold text-muted">{label}</p>}
      <ul className="flex flex-col gap-px">{children}</ul>
    </div>
  );
}

/** Wrap the router's link: `<NavItem active><NavLink …/></NavItem>`. */
export function NavItem({ active, children }: { active?: boolean; children: ReactNode }) {
  return (
    <li>
      <Slot
        aria-current={active ? "page" : undefined}
        className={cn(
          "flex h-8 items-center gap-2 rounded-sm px-2 text-label text-ink hover:bg-line-soft",
          active && "bg-page font-semibold shadow-[inset_2px_0_0_var(--rise-color-brand-ink)]",
        )}
      >
        {children}
      </Slot>
    </li>
  );
}

/** Page title line with the page's main action on the right. */
export function PageHeader({ title, meta, actions }: { title: string; meta?: ReactNode; actions?: ReactNode }) {
  return (
    <div className="mb-5 flex flex-wrap items-end justify-between gap-4">
      <div>
        <h1 className="text-title font-semibold">{title}</h1>
        {meta && <p className="mt-0.5 text-label text-muted">{meta}</p>}
      </div>
      {actions && <div className="flex items-center gap-2">{actions}</div>}
    </div>
  );
}
