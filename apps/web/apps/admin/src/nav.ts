/**
 * Rise Admin navigation, grouped as in the specification. An item shows only when
 * GET /me lists its permission; a group shows only when one of its items does.
 * Screens are added here as they are built (A-21 settings, A-24 audit, ...).
 */
export interface NavEntry {
  key: string;
  path: string;
  permission: string;
}

export interface NavSection {
  group: "operations" | "partners" | "customers" | "finance" | "configuration" | "reports";
  items: NavEntry[];
}

export const PERMISSIONS = {
  staffManage: "STAFF_MANAGE",
} as const;

export const navigation: NavSection[] = [
  { group: "operations", items: [] },
  { group: "partners", items: [] },
  { group: "customers", items: [] },
  { group: "finance", items: [] },
  { group: "configuration", items: [{ key: "staff", path: "/staff", permission: PERMISSIONS.staffManage }] },
  { group: "reports", items: [] },
];

export function visibleNavigation(permissions: string[]): NavSection[] {
  return navigation
    .map((s) => ({ ...s, items: s.items.filter((i) => permissions.includes(i.permission)) }))
    .filter((s) => s.items.length > 0);
}
