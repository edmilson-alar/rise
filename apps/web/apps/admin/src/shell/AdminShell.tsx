import { InactivitySignOut, useAuth, useMe } from "@rise/auth";
import { useTranslation } from "@rise/i18n";
import { Banner, Menu, MenuContent, MenuItem, MenuLabel, MenuSeparator, MenuTrigger, NavGroup, NavItem, Shell } from "@rise/ui";
import { ChevronDown, LogOut, Users } from "lucide-react";
import type { ReactNode } from "react";
import { NavLink, useLocation } from "react-router";

import { visibleNavigation } from "../nav";

const icons: Record<string, typeof Users> = { staff: Users };

/** Console frame: navigation built from /me permissions, signed-in user and role, inactivity sign-out. */
export function AdminShell({ children }: { children: ReactNode }) {
  const { t } = useTranslation();
  const me = useMe();
  const { signOut, online } = useAuth();
  const { pathname } = useLocation();
  const role = me.roles[0]?.role;
  const name = [me.firstName, me.lastName].filter(Boolean).join(" ");

  return (
    <Shell
      density="compact"
      product="Rise Admin"
      navLabel={t("shell.navigation")}
      nav={visibleNavigation(me.permissions).map((section) => (
        <NavGroup key={section.group} label={t(`shell.groups.${section.group}`)}>
          {section.items.map((item) => {
            const Icon = icons[item.key];
            return (
              <NavItem key={item.key} active={pathname.startsWith(item.path)}>
                <NavLink to={item.path}>
                  {Icon && <Icon aria-hidden className="size-4" />}
                  {t(`shell.items.${item.key}`)}
                </NavLink>
              </NavItem>
            );
          })}
        </NavGroup>
      ))}
      header={
        <Menu>
          <MenuTrigger className="flex items-center gap-2 rounded-sm px-2 py-1 text-left hover:bg-sunken">
            <span className="flex flex-col leading-tight">
              <span className="text-label font-semibold">{name}</span>
              {role && <span className="text-caption text-muted">{t(`roles.${role}`)}</span>}
            </span>
            <ChevronDown aria-hidden className="size-4 text-muted" />
          </MenuTrigger>
          <MenuContent>
            <MenuLabel>{me.email}</MenuLabel>
            <MenuSeparator />
            <MenuItem onSelect={() => void signOut()}>
              <LogOut aria-hidden className="size-4" />
              {t("common.signOut")}
            </MenuItem>
          </MenuContent>
        </Menu>
      }
    >
      {!online && <Banner tone="offline" className="mb-4">{t("common.offline")}</Banner>}
      {children}
      <InactivitySignOut />
    </Shell>
  );
}
