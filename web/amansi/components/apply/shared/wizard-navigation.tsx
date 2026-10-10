import { ChevronLeft, ChevronRight } from "lucide-react";
import { ActionButton } from "./action-button";

type WizardNavigationProps = {
  backLabel: string;
  nextLabel: string;
  canGoBack: boolean;
  loading?: boolean;
  nextDisabled?: boolean;
  onBack: () => void;
  onNext: () => void;
};

export function WizardNavigation({ backLabel, nextLabel, canGoBack, loading, nextDisabled, onBack, onNext }: WizardNavigationProps) {
  return (
    <div className="flex items-center justify-between gap-3 border-t border-line pt-6">
      <ActionButton type="button" variant="outline" onClick={onBack} disabled={!canGoBack || loading}>
        <ChevronLeft aria-hidden className="size-4" />
        {backLabel}
      </ActionButton>
      <ActionButton type="button" onClick={onNext} loading={loading} disabled={nextDisabled}>
        {nextLabel}
        <ChevronRight aria-hidden className="size-4" />
      </ActionButton>
    </div>
  );
}
