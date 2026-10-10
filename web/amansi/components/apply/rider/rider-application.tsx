"use client";

import { useState } from "react";
import { RIDER_WIZARD_STAGES } from "@/lib/apply/rider/rider-wizard-stages";
import type { RiderAccountState } from "@/lib/apply/rider/rider-account-state";
import type { RiderApplicationStage } from "@/lib/apply/rider/rider-application-stage";
import type { RiderPersonalValues } from "@/lib/apply/rider/rider-personal-values";
import type { RiderVehicleValues } from "@/lib/apply/rider/rider-vehicle-values";
import type { RiderDocumentType } from "@/lib/apply/rider-document-type";
import type { RiderVerificationResult } from "@/lib/apply/rider-verification-result";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import type { Locale } from "@/lib/i18n/locale";
import { AlertMessage } from "../shared/alert-message";
import { StepIndicator } from "../shared/step-indicator";
import { VerificationPanel } from "../shared/verification-panel";
import { RiderAccountStep } from "./rider-account-step";
import { RiderApprovedPanel } from "./rider-approved-panel";
import { RiderDocumentsStep } from "./rider-documents-step";
import { RiderPersonalStep } from "./rider-personal-step";
import { RiderStatusPanel } from "./rider-status-panel";
import { RiderVehicleStep } from "./rider-vehicle-step";

type RiderApplicationProps = {
  lang: Locale;
  copy: ApplicationCopy;
};

const PENDING_APPROVAL = "PENDING_APPROVAL";

export function RiderApplication({ lang, copy }: RiderApplicationProps) {
  const [stage, setStage] = useState<RiderApplicationStage>("verify");
  const [personal, setPersonal] = useState<RiderPersonalValues>();
  const [vehicle, setVehicle] = useState<RiderVehicleValues>();
  const [uploaded, setUploaded] = useState<RiderDocumentType[]>([]);
  const [account, setAccount] = useState<RiderAccountState>({ status: null, statusReason: null });
  const [expired, setExpired] = useState(false);

  function expire() {
    setExpired(true);
    setStage("verify");
  }

  function onVerified(result: RiderVerificationResult) {
    if (result.approved) return setStage("approved");
    if (result.onboardingCompleted) {
      setAccount({ status: result.status, statusReason: result.statusReason });
      return setStage("status");
    }
    setStage("personal");
  }

  if (stage === "approved") return <RiderApprovedPanel lang={lang} copy={copy.rider.status} />;
  if (stage === "status") return <RiderStatusPanel lang={lang} copy={copy.rider.status} account={account} />;

  if (stage === "verify") {
    return (
      <div className="space-y-6">
        {expired ? <AlertMessage>{copy.common.sessionExpired}</AlertMessage> : null}
        <VerificationPanel<RiderVerificationResult> lang={lang} copy={copy} basePath="/api/apply/rider" requireConsent onVerified={onVerified} />
      </div>
    );
  }

  const index = RIDER_WIZARD_STAGES.indexOf(stage);
  const labels = RIDER_WIZARD_STAGES.map((key) => copy.rider.steps[key]);

  return (
    <div className="space-y-8">
      <StepIndicator labels={labels} currentIndex={index} progress={fillTemplate(copy.common.stepOf, { current: index + 1, total: RIDER_WIZARD_STAGES.length })} />
      {stage === "personal" ? <RiderPersonalStep
          copy={copy}
          defaultValues={personal}
          onDone={(values) => {
            setPersonal(values);
            setStage("vehicle");
          }}
          onSessionExpired={expire}
        /> : null}
      {stage === "vehicle" ? (
        <RiderVehicleStep
          copy={copy}
          defaultValues={vehicle}
          onBack={() => setStage("personal")}
          onDone={(values) => {
            setVehicle(values);
            setStage("documents");
          }}
          onSessionExpired={expire}
        />
      ) : null}
      {stage === "documents" && vehicle ? (
        <RiderDocumentsStep
          copy={copy}
          vehicleType={vehicle.vehicleType}
          uploaded={uploaded}
          onUploaded={(type) => setUploaded((current) => (current.includes(type) ? current : [...current, type]))}
          onBack={() => setStage("vehicle")}
          onDone={() => setStage("account")}
          onSessionExpired={expire}
        />
      ) : null}
      {stage === "account" ? (
        <RiderAccountStep
          lang={lang}
          copy={copy}
          onBack={() => setStage("documents")}
          onDone={() => {
            setAccount({ status: PENDING_APPROVAL, statusReason: null });
            setStage("status");
          }}
          onSessionExpired={expire}
        />
      ) : null}
    </div>
  );
}
