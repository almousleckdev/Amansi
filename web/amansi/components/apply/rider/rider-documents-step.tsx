"use client";

import { riderDocumentRequirements } from "@/lib/apply/rider/rider-document-requirements";
import type { VehicleType } from "@/lib/apply/rider/vehicle-type";
import type { RiderDocumentType } from "@/lib/apply/rider-document-type";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { WizardNavigation } from "../shared/wizard-navigation";
import { RiderDocumentCard } from "./rider-document-card";

type RiderDocumentsStepProps = {
  copy: ApplicationCopy;
  vehicleType: VehicleType;
  uploaded: RiderDocumentType[];
  onUploaded: (type: RiderDocumentType) => void;
  onBack: () => void;
  onDone: () => void;
  onSessionExpired: () => void;
};

export function RiderDocumentsStep({ copy, vehicleType, uploaded, onUploaded, onBack, onDone, onSessionExpired }: RiderDocumentsStepProps) {
  const requirements = riderDocumentRequirements(vehicleType);
  const complete = requirements.every((requirement) => !requirement.required || uploaded.includes(requirement.type));
  const { documents } = copy.rider;

  return (
    <div className="space-y-8">
      <div>
        <h2 className="text-2xl font-extrabold text-forest-950">{documents.title}</h2>
        <p className="mt-2 text-muted">{documents.intro}</p>
      </div>
      <ul className="space-y-3">
        {requirements.map((requirement) => (
          <RiderDocumentCard
            key={requirement.type}
            type={requirement.type}
            required={requirement.required}
            uploaded={uploaded.includes(requirement.type)}
            copy={copy}
            onUploaded={onUploaded}
            onSessionExpired={onSessionExpired}
          />
        ))}
      </ul>
      {!complete ? <p className="text-sm text-muted">{documents.remaining}</p> : null}
      <WizardNavigation backLabel={copy.common.back} nextLabel={copy.common.continue} canGoBack nextDisabled={!complete} onBack={onBack} onNext={onDone} />
    </div>
  );
}
