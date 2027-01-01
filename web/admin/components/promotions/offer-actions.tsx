import { Button } from "@/components/ui/button";
import type { OfferOwner } from "@/lib/promotions/offer-owner";
import type { OfferStatus } from "@/lib/promotions/offer-status";

type OfferActionsProps = {
  status: OfferStatus;
  owner: OfferOwner;
  canManage: boolean;
  onAct: (action: "activate" | "pause" | "resume" | "end") => void;
  onEdit: () => void;
  onPauseWithReason: () => void;
};

export function OfferActions({ status, owner, canManage, onAct, onEdit, onPauseWithReason }: OfferActionsProps) {
  const own = owner === "PLATFORM";
  const editable = own && (status === "DRAFT" || status === "PAUSED");

  return (
    <div className="flex flex-wrap gap-2">
      {canManage && own && status === "DRAFT" ? (
        <Button size="sm" onClick={() => onAct("activate")}>
          Go live
        </Button>
      ) : null}
      {canManage && status === "ACTIVE" ? (
        <Button size="sm" variant="outline" onClick={() => (own ? onAct("pause") : onPauseWithReason())}>
          Pause
        </Button>
      ) : null}
      {canManage && status === "PAUSED" ? (
        <Button size="sm" variant="outline" onClick={() => onAct("resume")}>
          Resume
        </Button>
      ) : null}
      {canManage && editable ? (
        <Button size="sm" variant="outline" onClick={onEdit}>
          Edit
        </Button>
      ) : null}
      {canManage && status !== "ENDED" && status !== "REJECTED" ? (
        <Button size="sm" variant="ghost" onClick={() => onAct("end")}>
          End
        </Button>
      ) : null}
    </div>
  );
}
