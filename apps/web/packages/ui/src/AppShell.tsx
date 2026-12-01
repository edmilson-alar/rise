import type { ReactNode } from "react";

import { RiseMark } from "./RiseMark";

/** Page frame shared by the Merchant Portal and Rise Admin. Navigation is added from Sprint 2. */
export function AppShell({ title, children }: { title: string; children: ReactNode }) {
  return (
    <div className="min-h-screen bg-surface">
      <header className="flex items-center gap-3 border-b border-line bg-card px-6 py-3">
        <RiseMark size={36} />
        <h1 className="text-lg font-semibold text-ink">{title}</h1>
      </header>
      <main className="mx-auto max-w-5xl p-6">{children}</main>
    </div>
  );
}
