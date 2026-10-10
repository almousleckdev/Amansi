import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import { ActionButton } from "../shared/action-button";
import { AlertMessage } from "../shared/alert-message";

type LocationRetryPanelProps = {
  copy: ApplicationCopy["vendor"];
  reason: string;
  retrying: boolean;
  onRetry: () => void;
};

export function LocationRetryPanel({ copy, reason, retrying, onRetry }: LocationRetryPanelProps) {
  return (
    <div className="space-y-6">
      <AlertMessage>{fillTemplate(copy.locationFailed, { reason })}</AlertMessage>
      <ActionButton type="button" onClick={onRetry} loading={retrying}>
        {retrying ? copy.retrying : copy.retryLocation}
      </ActionButton>
    </div>
  );
}
