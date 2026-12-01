import { useMe } from "@rise/auth";
import { useTranslation } from "@rise/i18n";
import { PageHeader, StateBlock } from "@rise/ui";
import { Navigate } from "react-router";

import { visibleNavigation } from "../../nav";

/** Opens the first screen the user may use; otherwise says what comes next. */
export function HomePage() {
  const { t } = useTranslation();
  const me = useMe();
  const first = visibleNavigation(me.permissions)[0]?.items[0];
  if (first) return <Navigate to={first.path} replace />;
  return (
    <>
      <PageHeader title={t("admin.homeTitle")} />
      <StateBlock title={t("admin.homeEmptyTitle")}>{t("admin.homeEmptyBody")}</StateBlock>
    </>
  );
}
