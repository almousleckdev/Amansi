"use client";

import { useState } from "react";
import type { VendorApplicationStage } from "@/lib/apply/vendor/vendor-application-stage";
import type { VendorVerificationResult } from "@/lib/apply/vendor-verification-result";
import { VENDOR_PANEL_URL } from "@/lib/config/site";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import type { Locale } from "@/lib/i18n/locale";
import { localizedPath } from "@/lib/i18n/localized-path";
import { AlertMessage } from "../shared/alert-message";
import { VerificationPanel } from "../shared/verification-panel";
import { VendorOutcomePanel } from "./vendor-outcome-panel";
import { VendorWizard } from "./vendor-wizard";

type VendorApplicationProps = {
  lang: Locale;
  copy: ApplicationCopy;
};

export function VendorApplication({ lang, copy }: VendorApplicationProps) {
  const [stage, setStage] = useState<VendorApplicationStage>("verify");
  const [expired, setExpired] = useState(false);
  const { vendor } = copy;

  if (stage === "linked") {
    return <VendorOutcomePanel tone="info" title={vendor.linked.title} body={vendor.linked.body} panelLabel={vendor.linked.panel} panelUrl={VENDOR_PANEL_URL} />;
  }

  if (stage === "submitted") {
    return (
      <VendorOutcomePanel
        tone="success"
        title={vendor.done.title}
        body={vendor.done.body}
        panelLabel={vendor.done.panel}
        panelUrl={VENDOR_PANEL_URL}
        homeLabel={vendor.done.home}
        homeHref={localizedPath(lang)}
      />
    );
  }

  if (stage === "wizard") {
    return (
      <VendorWizard
        copy={copy}
        onSubmitted={() => setStage("submitted")}
        onSessionExpired={() => {
          setExpired(true);
          setStage("verify");
        }}
      />
    );
  }

  return (
    <div className="space-y-6">
      {expired ? <AlertMessage>{copy.common.sessionExpired}</AlertMessage> : null}
      <VerificationPanel<VendorVerificationResult>
        lang={lang}
        copy={copy}
        basePath="/api/apply/vendor"
        requireConsent={false}
        onVerified={(result) => setStage(result.linkedToBusiness ? "linked" : "wizard")}
      />
    </div>
  );
}
