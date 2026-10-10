"use client";

import { useState } from "react";
import { clientFetch } from "@/lib/api/client-fetch";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import { OTP_LENGTH, OTP_RESEND_SECONDS } from "@/lib/validation/otp-code";
import { AlertMessage } from "./alert-message";
import { errorText } from "./error-text";
import { OtpInput } from "./otp-input";
import { useCountdown } from "./use-countdown";

type CodeStepProps<TResult> = {
  copy: ApplicationCopy;
  phoneNumber: string;
  requestPath: string;
  verifyPath: string;
  onChangeNumber: () => void;
  onVerified: (result: TResult) => void;
};

export function CodeStep<TResult>({ copy, phoneNumber, requestPath, verifyPath, onChangeNumber, onVerified }: CodeStepProps<TResult>) {
  const [code, setCode] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string>();
  const { seconds, restart } = useCountdown(OTP_RESEND_SECONDS);
  const { verify, common } = copy;

  async function submit(value: string) {
    if (value.length !== OTP_LENGTH || busy) return;
    setBusy(true);
    setError(undefined);
    try {
      onVerified(await clientFetch<TResult>(verifyPath, { method: "POST", body: { phoneNumber, code: value } }));
    } catch (failure) {
      setError(errorText(failure, common.genericError));
      setCode("");
    } finally {
      setBusy(false);
    }
  }

  async function resend() {
    setError(undefined);
    try {
      await clientFetch(requestPath, { method: "POST", body: { phoneNumber } });
      setCode("");
      restart();
    } catch (failure) {
      setError(errorText(failure, common.genericError));
    }
  }

  return (
    <div className="space-y-6">
      <div>
        <p className="mb-1 text-sm font-semibold text-forest-950">{verify.codeLabel}</p>
        <p className="text-sm text-muted">{fillTemplate(verify.codeSentTo, { phone: phoneNumber })}</p>
      </div>
      <OtpInput id="apply-code" label={verify.codeLabel} value={code} disabled={busy} invalid={Boolean(error)} onChange={setCode} onComplete={submit} />
      {error ? <AlertMessage>{error}</AlertMessage> : null}
      <p aria-live="polite" className="text-sm text-muted">
        {busy ? verify.verifying : null}
      </p>
      <div className="flex flex-wrap items-center gap-5 text-sm font-semibold">
        <button
          type="button"
          onClick={resend}
          disabled={seconds > 0 || busy}
          className="text-forest-700 underline underline-offset-4 transition hover:text-forest-950 disabled:cursor-not-allowed disabled:text-muted disabled:no-underline"
        >
          {seconds > 0 ? fillTemplate(verify.resendIn, { seconds }) : verify.resend}
        </button>
        <button type="button" onClick={onChangeNumber} className="text-muted underline underline-offset-4 transition hover:text-forest-950">
          {verify.changeNumber}
        </button>
      </div>
    </div>
  );
}
