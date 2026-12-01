import { useTranslation } from "@rise/i18n";
import { PageHeader, StateBlock } from "@rise/ui";

/** Dashboard until orders arrive: says what it will show and what happens next. */
export function HomePage() {
  const { t } = useTranslation();
  return (
    <>
      <PageHeader title={t("portal.homeTitle")} />
      <StateBlock title={t("portal.emptyTitle")}>
        <p>{t("portal.emptyBody")}</p>
        <p className="mt-3 text-ink">{t("portal.emptyNext")}</p>
      </StateBlock>
    </>
  );
}
