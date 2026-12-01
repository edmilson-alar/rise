import { getListStaffQueryKey, useListStaff, type StaffUser, type StaffUserPage, type StaffUserStatus } from "@rise/api";
import { useAuth, useMe } from "@rise/auth";
import { formatDateTime, useTranslation } from "@rise/i18n";
import {
  Banner,
  Button,
  ErrorState,
  Input,
  Label,
  Menu,
  MenuContent,
  MenuItem,
  MenuTrigger,
  PageHeader,
  Skeleton,
  StateBlock,
  StatusText,
  Table,
  TBody,
  TD,
  TH,
  THead,
  TR,
  type StatusFamily,
} from "@rise/ui";
import { createColumnHelper, tableFeatures, useTable } from "@tanstack/react-table";
import { keepPreviousData, useQueryClient } from "@tanstack/react-query";
import { MoreHorizontal, Plus, Search } from "lucide-react";
import { useEffect, useMemo, useState } from "react";

import { ChangeDialog, displayName, InviteDialog, type ChangeKind } from "./StaffDialogs";

const PAGE_SIZE = 20;
const features = tableFeatures({});
const helper = createColumnHelper<typeof features, StaffUser>();
const noRows: StaffUser[] = [];

const statusFamily: Record<StaffUserStatus, StatusFamily> = {
  active: "success",
  invited: "info",
  locked: "warning",
  deactivated: "neutral",
};

function useDebounced<T>(value: T, ms = 300): T {
  const [v, setV] = useState(value);
  useEffect(() => {
    const id = window.setTimeout(() => setV(value), ms);
    return () => window.clearTimeout(id);
  }, [value, ms]);
  return v;
}

/** A-23 Staff and roles: platform admins invite, change role, deactivate and reactivate. */
export function StaffPage() {
  const { t, i18n } = useTranslation();
  const me = useMe();
  const { online } = useAuth();
  const queryClient = useQueryClient();
  const [q, setQ] = useState("");
  const search = useDebounced(q.trim());
  const [page, setPage] = useState(0);
  const [inviting, setInviting] = useState(false);
  const [change, setChange] = useState<{ kind: ChangeKind; user: StaffUser } | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  const query = useListStaff({ q: search || undefined, page, size: PAGE_SIZE }, { query: { placeholderData: keepPreviousData } });
  const data = query.data?.data as StaffUserPage | undefined;
  const reload = () => queryClient.invalidateQueries({ queryKey: getListStaffQueryKey() });

  useEffect(() => setPage(0), [search]);

  const columns = useMemo(
    () =>
      helper.columns([
      helper.display({
        id: "name",
        header: t("admin.staff.colName"),
        cell: ({ row }) => (
          <span className="font-semibold">
            {displayName(row.original)}
            {row.original.id === me.id && <span className="ml-1.5 font-normal text-muted">({t("common.you")})</span>}
          </span>
        ),
      }),
      helper.display({
        id: "email",
        header: t("admin.staff.colEmail"),
        cell: ({ row }) => <span className="text-muted">{row.original.email}</span>,
      }),
      helper.display({ id: "role", header: t("admin.staff.colRole"), cell: ({ row }) => t(`roles.${row.original.role}`) }),
      helper.display({
        id: "status",
        header: t("admin.staff.colStatus"),
        cell: ({ row }) => (
          <StatusText family={statusFamily[row.original.status]}>{t(`admin.staff.status.${row.original.status}`)}</StatusText>
        ),
      }),
      helper.display({
        id: "lastSignIn",
        header: t("admin.staff.colLastSignIn"),
        cell: ({ row }) => (
          <span className="tabular text-muted">
            {row.original.lastSignInAt ? formatDateTime(row.original.lastSignInAt, i18n.language === "en" ? "en" : "pt") : t("common.never")}
          </span>
        ),
      }),
      helper.display({
        id: "actions",
        header: () => <span className="sr-only">{t("admin.staff.colActions")}</span>,
        cell: ({ row }) => {
          const u = row.original;
          const own = u.id === me.id;
          const label = own ? t("admin.staff.ownRow") : t("admin.staff.actionsFor", { name: displayName(u) });
          return (
            <div className="flex justify-end">
              <Menu>
                <MenuTrigger asChild disabled={own}>
                  <Button variant="ghost" size="icon" aria-label={label} title={label} disabled={own}>
                    <MoreHorizontal aria-hidden className="size-4" />
                  </Button>
                </MenuTrigger>
                <MenuContent>
                  {u.status !== "deactivated" && (
                    <MenuItem onSelect={() => setChange({ kind: "role", user: u })}>{t("admin.staff.changeRole")}</MenuItem>
                  )}
                  {u.status === "deactivated" ? (
                    <MenuItem onSelect={() => setChange({ kind: "reactivate", user: u })}>{t("admin.staff.reactivate")}</MenuItem>
                  ) : (
                    <MenuItem className="text-danger" onSelect={() => setChange({ kind: "deactivate", user: u })}>
                      {t("admin.staff.deactivate")}
                    </MenuItem>
                  )}
                </MenuContent>
              </Menu>
            </div>
          );
        },
      }),
      ]),
    [t, i18n.language, me.id],
  );

  const table = useTable({ features, columns, data: data?.items ?? noRows, getRowId: (u) => u.id });
  const pages = data ? Math.max(1, Math.ceil(data.total / PAGE_SIZE)) : 1;

  let body;
  if (query.isPending) {
    body = (
      <div aria-busy="true" aria-label={t("common.loading")} className="flex flex-col gap-3 border-y border-line py-3">
        {Array.from({ length: 6 }, (_, i) => (
          <div key={i} className="flex gap-6 px-3">
            <Skeleton className="h-4 w-40" />
            <Skeleton className="h-4 w-56" />
            <Skeleton className="h-4 w-32" />
            <Skeleton className="h-4 w-20" />
          </div>
        ))}
      </div>
    );
  } else if (query.isError && !data) {
    body = (
      <ErrorState
        title={t("admin.staff.loadError")}
        retryLabel={t("common.tryAgain")}
        onRetry={() => void query.refetch()}
        retrying={query.isFetching}
      />
    );
  } else if (data && data.items.length === 0 && search) {
    body = (
      <StateBlock
        title={t("admin.staff.noResults", { q: search })}
        action={
          <Button variant="secondary" onClick={() => setQ("")}>
            {t("admin.staff.clearSearch")}
          </Button>
        }
      />
    );
  } else {
    body = (
      <>
        <Table aria-label={t("admin.staff.title")}>
          <THead>
            {table.getHeaderGroups().map((hg) => (
              <TR key={hg.id}>
                {hg.headers.map((h) => (
                  <TH key={h.id} className={h.id === "actions" ? "w-12" : undefined}>
                    {h.isPlaceholder ? null : <table.FlexRender header={h} />}
                  </TH>
                ))}
              </TR>
            ))}
          </THead>
          <TBody>
            {table.getRowModel().rows.map((r) => (
              <TR key={r.id} className="hover:bg-sunken/60">
                {r.getAllCells().map((c) => (
                  <TD key={c.id}>
                    <table.FlexRender cell={c} />
                  </TD>
                ))}
              </TR>
            ))}
          </TBody>
        </Table>
        {data && data.total <= 1 && !search && (
          <StateBlock
            title={t("admin.staff.emptyTitle")}
            action={<Button onClick={() => setInviting(true)}>{t("admin.staff.invite")}</Button>}
          >
            {t("admin.staff.emptyBody")}
          </StateBlock>
        )}
        {pages > 1 && (
          <div className="mt-3 flex items-center justify-end gap-3 text-label">
            <span className="text-muted">{t("admin.staff.pageOf", { page: page + 1, pages })}</span>
            <Button size="sm" variant="secondary" disabled={page === 0} onClick={() => setPage((p) => p - 1)}>
              {t("admin.staff.previous")}
            </Button>
            <Button size="sm" variant="secondary" disabled={page + 1 >= pages} onClick={() => setPage((p) => p + 1)}>
              {t("admin.staff.next")}
            </Button>
          </div>
        )}
      </>
    );
  }

  return (
    <>
      <PageHeader
        title={t("admin.staff.title")}
        meta={data ? t("admin.staff.count", { count: data.total }) : undefined}
        actions={
          <Button size="sm" onClick={() => setInviting(true)}>
            <Plus aria-hidden className="size-4" />
            {t("admin.staff.invite")}
          </Button>
        }
      />
      <div className="flex flex-col gap-4">
        {online && query.isError && data && <Banner tone="offline">{t("common.offline")}</Banner>}
        {notice && (
          <Banner
            tone="success"
            action={
              <Button variant="link" size="sm" onClick={() => setNotice(null)}>
                {t("common.close")}
              </Button>
            }
          >
            {notice}
          </Banner>
        )}
        <div className="flex max-w-sm flex-col gap-1.5">
          <Label htmlFor="staff-search">{t("admin.staff.search")}</Label>
          <div className="relative">
            <Search aria-hidden className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted" />
            <Input id="staff-search" type="search" className="h-8 pl-9 text-label" value={q} onChange={(e) => setQ(e.target.value)} />
          </div>
        </div>
        <div>{body}</div>
      </div>
      <InviteDialog
        open={inviting}
        onClose={() => setInviting(false)}
        onDone={(u) => {
          setInviting(false);
          setNotice(t("admin.staff.invited", { email: u.email }));
          void reload();
        }}
      />
      {change && (
        <ChangeDialog
          key={`${change.kind}-${change.user.id}`}
          kind={change.kind}
          user={change.user}
          onClose={() => setChange(null)}
          onConflict={() => void reload()}
          onDone={(_, message) => {
            setChange(null);
            setNotice(message);
            void reload();
          }}
        />
      )}
    </>
  );
}
