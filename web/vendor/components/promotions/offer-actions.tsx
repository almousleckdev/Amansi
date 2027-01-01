import { Button } from "@/components/ui/button";
import type { OfferStatus } from "@/lib/promotions/offer-status";

type OfferActionsProps = {
  status: OfferStatus;
  pausedByPlatform: boolean;
  canManage: boolean;
  canEdit?: boolean;
  onAct: (action: "submit" | "pause" | "resume" | "end") => void;
  onEdit: () => void;
};

export function OfferActions({ status, pausedByPlatform, canManage, canEdit = true, onAct, onEdit }: OfferActionsProps) {
  if (!canManage) return null;
  const editable = canEdit && (status === "DRAFT" || status === "PAUSED" || status === "REJECTED");

  return (
    <div className="flex flex-wrap gap-2">
      {status === "DRAFT" || status === "REJECTED" ? (
        <Button size="sm" onClick={() => onAct("submit")}>
          Publish
        </Button>
      ) : null}
      {status === "ACTIVE" ? (
        <Button size="sm" variant="outline" onClick={() => onAct("pause")}>
          Pause
        </Button>
      ) : null}
      {status === "PAUSED" && !pausedByPlatform ? (
        <Button size="sm" variant="outline" onClick={() => onAct("resume")}>
          Resume
        </Button>
      ) : null}
      {editable ? (
        <Button size="sm" variant="outline" onClick={onEdit}>
          Edit
        </Button>
      ) : null}
      {status !== "ENDED" ? (
        <Button size="sm" variant="ghost" onClick={() => onAct("end")}>
          End
        </Button>
      ) : null}
    </div>
  );
}
