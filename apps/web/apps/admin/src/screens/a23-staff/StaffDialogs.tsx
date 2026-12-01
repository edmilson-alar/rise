import { zodResolver } from "@hookform/resolvers/zod";
import { useInviteStaff, useUpdateStaff, type StaffRole, type StaffUser } from "@rise/api";
import { problemText, toProblem, type RiseProblem } from "@rise/auth";
import { useTranslation } from "@rise/i18n";
import { Banner, Button, Dialog, DialogContent, Field, Input, Select, Textarea } from "@rise/ui";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { z } from "zod";

export const staffRoles: StaffRole[] = ["operations-agent", "finance-officer", "platform-admin"];

export const displayName = (u: Pick<StaffUser, "firstName" | "lastName">) => [u.firstName, u.lastName].filter(Boolean).join(" ");

function useRoleOptions() {
  const { t } = useTranslation();
  return staffRoles.map((r) => ({ value: r, label: t(`roles.${r}`) }));
}

function DialogBanner({ problem }: { problem: RiseProblem | null }) {
  const { t } = useTranslation();
  if (!problem) return null;
  return (
    <Banner tone={problem.code === "NETWORK" ? "offline" : problem.code === "CONFLICT_VERSION" ? "warning" : "danger"}>
      {problemText(t, problem)}
    </Banner>
  );
}

/** Invite: email, name and role; the person gets an email to set a password. */
export function InviteDialog({ open, onClose, onDone }: { open: boolean; onClose: () => void; onDone: (u: StaffUser) => void }) {
  const { t } = useTranslation();
  const invite = useInviteStaff();
  const [problem, setProblem] = useState<RiseProblem | null>(null);
  const schema = z.object({
    email: z.string().trim().min(1, t("admin.staff.emailRequired")).pipe(z.email(t("admin.staff.emailInvalid"))),
    firstName: z.string().trim().min(1, t("admin.staff.firstNameRequired")).max(60),
    lastName: z.string().trim().max(60).optional(),
    role: z.enum(["operations-agent", "finance-officer", "platform-admin"]),
  });
  type Values = z.infer<typeof schema>;
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: { email: "", firstName: "", lastName: "", role: "operations-agent" },
  });
  const roles = useRoleOptions();

  const submit = form.handleSubmit(async (values) => {
    setProblem(null);
    try {
      const res = await invite.mutateAsync({ data: { ...values, lastName: values.lastName || undefined } });
      form.reset();
      onDone(res.data as StaffUser);
    } catch (e) {
      const p = toProblem(e);
      if (p.code === "STAFF_EMAIL_TAKEN") form.setError("email", { message: p.detail ?? t("common.errorGeneric") });
      else setProblem(p);
    }
  });

  return (
    <Dialog open={open} onOpenChange={(o) => !o && onClose()}>
      <DialogContent
        title={t("admin.staff.inviteTitle")}
        description={t("admin.staff.inviteBody")}
        closeLabel={t("common.close")}
        footer={
          <>
            <Button variant="secondary" onClick={onClose}>
              {t("common.cancel")}
            </Button>
            <Button type="submit" form="invite-form" loading={invite.isPending} loadingText={t("admin.staff.inviteSending")}>
              {t("admin.staff.inviteSubmit")}
            </Button>
          </>
        }
      >
        <form id="invite-form" onSubmit={submit} className="flex flex-col gap-4" noValidate>
          <DialogBanner problem={problem} />
          <Field label={t("auth.workEmail")} error={form.formState.errors.email?.message}>
            <Input type="email" autoComplete="off" {...form.register("email")} />
          </Field>
          <div className="grid grid-cols-2 gap-3">
            <Field label={t("admin.staff.firstName")} error={form.formState.errors.firstName?.message}>
              <Input {...form.register("firstName")} />
            </Field>
            <Field label={t("admin.staff.lastName")} optionalText={t("common.optional")}>
              <Input {...form.register("lastName")} />
            </Field>
          </div>
          <Field label={t("admin.staff.role")}>
            <Controller
              control={form.control}
              name="role"
              render={({ field }) => <Select value={field.value} onValueChange={field.onChange} options={roles} />}
            />
          </Field>
        </form>
      </DialogContent>
    </Dialog>
  );
}

export type ChangeKind = "role" | "deactivate" | "reactivate";

/** Change role, deactivate or reactivate: always with a reason (audited) and the version read. */
export function ChangeDialog({
  kind,
  user,
  onClose,
  onDone,
  onConflict,
}: {
  kind: ChangeKind;
  user: StaffUser;
  onClose: () => void;
  onDone: (u: StaffUser, message: string) => void;
  onConflict: () => void;
}) {
  const { t } = useTranslation();
  const update = useUpdateStaff();
  const [problem, setProblem] = useState<RiseProblem | null>(null);
  const roles = useRoleOptions();
  const name = displayName(user);
  const schema = z.object({
    role: z.enum(["operations-agent", "finance-officer", "platform-admin"]),
    reason: z.string().trim().min(3, t("admin.staff.reasonRequired")).max(500),
  });
  type Values = z.infer<typeof schema>;
  const form = useForm<Values>({ resolver: zodResolver(schema), defaultValues: { role: user.role, reason: "" } });

  const copy = {
    role: { title: t("admin.staff.roleTitle", { name }), body: t("admin.staff.roleBody"), submit: t("admin.staff.roleSubmit") },
    deactivate: {
      title: t("admin.staff.deactivateTitle", { name }),
      body: t("admin.staff.deactivateBody"),
      submit: t("admin.staff.deactivate"),
    },
    reactivate: {
      title: t("admin.staff.reactivateTitle", { name }),
      body: t("admin.staff.reactivateBody"),
      submit: t("admin.staff.reactivate"),
    },
  }[kind];

  const submit = form.handleSubmit(async ({ role, reason }) => {
    setProblem(null);
    try {
      const data =
        kind === "role"
          ? { role, reason, version: user.version }
          : { active: kind === "reactivate", reason, version: user.version };
      const res = await update.mutateAsync({ id: user.id, data });
      const updated = res.data as StaffUser;
      const message =
        kind === "role"
          ? t("admin.staff.roleChanged", { name, role: t(`roles.${updated.role}`) })
          : t(kind === "deactivate" ? "admin.staff.deactivated" : "admin.staff.reactivated", { name });
      onDone(updated, message);
    } catch (e) {
      const p = toProblem(e);
      setProblem(p);
      if (p.code === "CONFLICT_VERSION") onConflict();
    }
  });

  return (
    <Dialog open onOpenChange={(o) => !o && onClose()}>
      <DialogContent
        title={copy.title}
        description={copy.body}
        closeLabel={t("common.close")}
        footer={
          <>
            <Button variant="secondary" onClick={onClose}>
              {t("common.cancel")}
            </Button>
            <Button
              type="submit"
              form="change-form"
              variant={kind === "deactivate" ? "danger" : "primary"}
              loading={update.isPending}
              loadingText={t("admin.staff.saving")}
              disabled={problem?.code === "CONFLICT_VERSION"}
            >
              {copy.submit}
            </Button>
          </>
        }
      >
        <form id="change-form" onSubmit={submit} className="flex flex-col gap-4" noValidate>
          <DialogBanner problem={problem} />
          {kind === "role" && (
            <Field label={t("admin.staff.role")}>
              <Controller
                control={form.control}
                name="role"
                render={({ field }) => <Select value={field.value} onValueChange={field.onChange} options={roles} />}
              />
            </Field>
          )}
          <Field label={t("admin.staff.reason")} hint={t("admin.staff.reasonHint")} error={form.formState.errors.reason?.message}>
            <Textarea rows={3} {...form.register("reason")} />
          </Field>
        </form>
      </DialogContent>
    </Dialog>
  );
}
