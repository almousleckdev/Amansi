"use client";

import { useState } from "react";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import type { Locale } from "@/lib/i18n/locale";
import { CodeStep } from "./code-step";
import { PhoneStep } from "./phone-step";

type VerificationPanelProps<TResult> = {
  lang: Locale;
  copy: ApplicationCopy;
  basePath: string;
  requireConsent: boolean;
  onVerified: (result: TResult) => void;
};

export function VerificationPanel<TResult>({ lang, copy, basePath, requireConsent, onVerified }: VerificationPanelProps<TResult>) {
  const [phoneNumber, setPhoneNumber] = useState("");
  const [codeSent, setCodeSent] = useState(false);
  const requestPath = `${basePath}/otp/request`;

  return (
    <div className="space-y-8">
      <div>
        <h2 className="text-2xl font-extrabold text-forest-950">{copy.verify.title}</h2>
        <p className="mt-2 text-muted">{copy.verify.body}</p>
      </div>
      {codeSent ? (
        <CodeStep<TResult>
          copy={copy}
          phoneNumber={phoneNumber}
          requestPath={requestPath}
          verifyPath={`${basePath}/otp/verify`}
          onChangeNumber={() => setCodeSent(false)}
          onVerified={onVerified}
        />
      ) : (
        <PhoneStep
          lang={lang}
          copy={copy}
          requestPath={requestPath}
          requireConsent={requireConsent}
          initialPhone={phoneNumber}
          onCodeSent={(value) => {
            setPhoneNumber(value);
            setCodeSent(true);
          }}
        />
      )}
    </div>
  );
}
