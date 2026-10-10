"use client";

import Link from "next/link";
import { useState, type FormEvent } from "react";
import { clientFetch } from "@/lib/api/client-fetch";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import type { Locale } from "@/lib/i18n/locale";
import { localizedPath } from "@/lib/i18n/localized-path";
import { E164_PATTERN } from "@/lib/validation/phone-number";
import { ActionButton } from "./action-button";
import { AlertMessage } from "./alert-message";
import { ConsentCheckbox } from "./consent-checkbox";
import { errorText } from "./error-text";
import { PhoneField } from "./phone-field";

type PhoneStepProps = {
  lang: Locale;
  copy: ApplicationCopy;
  requestPath: string;
  requireConsent: boolean;
  initialPhone: string;
  onCodeSent: (phoneNumber: string) => void;
};

export function PhoneStep({ lang, copy, requestPath, requireConsent, initialPhone, onCodeSent }: PhoneStepProps) {
  const [phone, setPhone] = useState(initialPhone);
  const [consent, setConsent] = useState(false);
  const [phoneError, setPhoneError] = useState<string>();
  const [consentError, setConsentError] = useState(false);
  const [formError, setFormError] = useState<string>();
  const [sending, setSending] = useState(false);
  const { verify, validation, common } = copy;

  async function submit(event: FormEvent) {
    event.preventDefault();
    setFormError(undefined);
    const validPhone = E164_PATTERN.test(phone);
    setPhoneError(validPhone ? undefined : validation.invalidPhone);
    const consentMissing = requireConsent && !consent;
    setConsentError(consentMissing);
    if (!validPhone || consentMissing) return;

    setSending(true);
    try {
      await clientFetch(requestPath, { method: "POST", body: { phoneNumber: phone } });
      onCodeSent(phone);
    } catch (error) {
      setFormError(errorText(error, common.genericError));
    } finally {
      setSending(false);
    }
  }

  return (
    <form onSubmit={submit} noValidate className="space-y-6">
      <PhoneField
        id="apply-phone"
        label={verify.phoneLabel}
        placeholder={verify.phoneHint}
        value={phone}
        error={phoneError}
        autoFocus
        onChange={(value) => {
          setPhone(value);
          setPhoneError(undefined);
        }}
      />
      {requireConsent ? (
        <div className="space-y-2">
          <ConsentCheckbox id="apply-consent" checked={consent} invalid={consentError} onChange={setConsent}>
            {verify.consentPrefix}
            <Link href={localizedPath(lang, "/legal/terms")} target="_blank" className="font-semibold text-forest-700 underline">
              {verify.terms}
            </Link>
            {verify.consentMiddle}
            <Link href={localizedPath(lang, "/legal/privacy")} target="_blank" className="font-semibold text-forest-700 underline">
              {verify.privacy}
            </Link>
            {verify.consentSuffix}
          </ConsentCheckbox>
          {consentError ? (
            <p role="alert" className="text-sm font-medium text-clay-500">
              {verify.consentRequired}
            </p>
          ) : null}
        </div>
      ) : null}
      {formError ? <AlertMessage>{formError}</AlertMessage> : null}
      <ActionButton type="submit" loading={sending}>
        {sending ? verify.sending : verify.sendCode}
      </ActionButton>
    </form>
  );
}
