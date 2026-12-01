import { useAuth, useMe } from "@rise/auth";
import { useTranslation } from "@rise/i18n";
import { Banner, Button, Label, NavGroup, NavItem, Select, Shell } from "@rise/ui";
import { Home, LogOut } from "lucide-react";
import type { ReactNode } from "react";
import { NavLink, useLocation } from "react-router";

/** Role-aware frame: store switcher on top, navigation, the signed-in user at the bottom. */
export function PortalShell({ children }: { children: ReactNode }) {
  const { t } = useTranslation();
  const me = useMe();
  const { signOut, online } = useAuth();
  const { pathname } = useLocation();
  const role = me.roles.find((g) => g.role !== "customer")?.role;

  return (
    <Shell
      product="Merchant Portal"
      navLabel={t("shell.navigation")}
      top={
        <div className="flex flex-col gap-1.5">
          <Label className="text-caption text-muted">{t("shell.store")}</Label>
          <Select
            aria-label={t("shell.store")}
            value="all"
            onValueChange={() => undefined}
            options={[{ value: "all", label: t("shell.allStores") }]}
            disabled
          />
          <p className="text-caption text-muted">{t("shell.storesLater")}</p>
        </div>
      }
      nav={
        <NavGroup>
          <NavItem active={pathname === "/"}>
            <NavLink to="/">
              <Home aria-hidden className="size-4" />
              {t("shell.home")}
            </NavLink>
          </NavItem>
        </NavGroup>
      }
      account={
        <div className="flex items-center justify-between gap-2">
          <div className="min-w-0">
            <p className="truncate text-label font-semibold">{[me.firstName, me.lastName].filter(Boolean).join(" ")}</p>
            {role && <p className="truncate text-caption text-muted">{t(`roles.${role}`)}</p>}
          </div>
          <Button variant="ghost" size="icon" aria-label={t("common.signOut")} title={t("common.signOut")} onClick={() => void signOut()}>
            <LogOut aria-hidden className="size-4" />
          </Button>
        </div>
      }
    >
      {!online && <Banner tone="offline" className="mb-4">{t("common.offline")}</Banner>}
      {children}
    </Shell>
  );
}
