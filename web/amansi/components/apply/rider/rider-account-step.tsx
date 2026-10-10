"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import Link from "next/link";
import { useMemo, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { clientFetch } from "@/lib/api/client-fetch";
import { createRiderAccountSchema } from "@/lib/apply/rider/rider-account-schema";
import type { RiderAccountValues } from "@/lib/apply/rider/rider-account-values";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import type { Locale } from "@/lib/i18n/locale";
import { localizedPath } from "@/lib/i18n/localized-path";
import { ActionButton } from "../shared/action-button";
import { AlertMessage } from "../shared/alert-message";
import { ConsentCheckbox } from "../shared/consent-checkbox";
import { errorText } from "../shared/error-text";
import { PasswordField } from "../shared/password-field";
import { isSessionExpired } from "../shared/session-expired";

type RiderAccountStepProps = {
  lang: Locale;
  copy: ApplicationCopy;
  onBack: () => void;
  onDone: () => void;
  onSessionExpired: () => void;
};

export function RiderAccountStep({ lang, copy, onBack, onDone, onSessionExpired }: RiderAccountStepProps) {
  const schema = useMemo(() => createRiderAccountSchema(copy.validation), [copy.validation]);
  const { register, control, handleSubmit, formState } = useForm<RiderAccountValues>({
    resolver: zodResolver(schema),
    defaultValues: { password: "", confirmPassword: "" },
  });
  const [formError, setFormError] = useState<string>();
  const { account } = copy.rider;
  const { errors, isSubmitting } = formState;
  const consentsMissing = Boolean(errors.terms || errors.privacy || errors.codeOfConduct || errors.goodStanding);

  async function submit(values: RiderAccountValues) {
    setFormError(undefined);
    try {
      await clientFetch("/api/apply/rider/submit", { method: "POST", body: values });
      onDone();
    } catch (error) {
      if (isSessionExpired(error)) onSessionExpired();
      else setFormError(errorText(error, copy.common.genericError));
    }
  }

  return (
    <form onSubmit={handleSubmit(submit)} noValidate className="space-y-8">
      <div>
        <h2 className="text-2xl font-extrabold text-forest-950">{account.title}</h2>
        <p className="mt-2 text-muted">{account.intro}</p>
      </div>
      <div className="grid gap-5 sm:grid-cols-2">
        <PasswordField id="password" label={account.password} showLabel={copy.common.show} hideLabel={copy.common.hide} error={errors.password?.message} {...register("password")} />
        <PasswordField id="confirmPassword" label={account.confirmPassword} showLabel={copy.common.show} hideLabel={copy.common.hide} error={errors.confirmPassword?.message} {...register("confirmPassword")} />
      </div>
      <fieldset className="space-y-3">
        <legend className="mb-2 text-lg font-extrabold text-forest-950">{account.consentsTitle}</legend>
        <Controller
          control={control}
          name="terms"
          render={({ field }) => (
            <ConsentCheckbox id="consent-terms" checked={field.value === true} invalid={Boolean(errors.terms)} onChange={field.onChange}>
              <Link href={localizedPath(lang, "/legal/terms")} target="_blank" className="underline">
                {account.terms}
              </Link>
            </ConsentCheckbox>
          )}
        />
        <Controller
          control={control}
          name="privacy"
          render={({ field }) => (
            <ConsentCheckbox id="consent-privacy" checked={field.value === true} invalid={Boolean(errors.privacy)} onChange={field.onChange}>
              <Link href={localizedPath(lang, "/legal/privacy")} target="_blank" className="underline">
                {account.privacy}
              </Link>
            </ConsentCheckbox>
          )}
        />
        <Controller
          control={control}
          name="codeOfConduct"
          render={({ field }) => (
            <ConsentCheckbox id="consent-conduct" checked={field.value === true} invalid={Boolean(errors.codeOfConduct)} onChange={field.onChange}>
              {account.conduct}
            </ConsentCheckbox>
          )}
        />
        <Controller
          control={control}
          name="goodStanding"
          render={({ field }) => (
            <ConsentCheckbox id="consent-standing" checked={field.value === true} invalid={Boolean(errors.goodStanding)} onChange={field.onChange}>
              {account.goodStanding}
            </ConsentCheckbox>
          )}
        />
        {consentsMissing ? (
          <p role="alert" className="text-sm font-medium text-clay-500">
            {account.consentsRequired}
          </p>
        ) : null}
      </fieldset>
      {formError ? <AlertMessage>{formError}</AlertMessage> : null}
      <div className="flex items-center justify-between gap-3 border-t border-line pt-6">
        <ActionButton type="button" variant="outline" onClick={onBack} disabled={isSubmitting}>
          {copy.common.back}
        </ActionButton>
        <ActionButton type="submit" loading={isSubmitting}>
          {isSubmitting ? account.submitting : account.submit}
        </ActionButton>
      </div>
    </form>
  );
}
