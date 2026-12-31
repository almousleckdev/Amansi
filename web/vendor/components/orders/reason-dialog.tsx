"use client";

import { useState } from "react";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Textarea } from "@/components/ui/textarea";

const MAX_REASON_LENGTH = 200;

type ReasonDialogProps = {
  open: boolean;
  title: string;
  confirmLabel: string;
  description?: string;
  onConfirm: (reason: string) => Promise<void> | void;
  onCancel: () => void;
  pending: boolean;
};

export function ReasonDialog({
  open,
  title,
  confirmLabel,
  description = "This reason will be shown to the customer.",
  onConfirm,
  onCancel,
  pending,
}: ReasonDialogProps) {
  const [reason, setReason] = useState("");

  const trimmedReason = reason.trim();
  const isInvalid = trimmedReason.length === 0 || trimmedReason.length > MAX_REASON_LENGTH;

  function handleConfirm() {
    void onConfirm(trimmedReason);
  }

  return (
    <Dialog open={open} onOpenChange={(next) => !next && onCancel()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          <DialogDescription>{description}</DialogDescription>
        </DialogHeader>

        <div className="flex flex-col gap-1.5">
          <Textarea
            rows={4}
            value={reason}
            onChange={(event) => setReason(event.target.value)}
            placeholder="Explain what happened"
          />
          <p className="text-right text-xs text-muted-foreground">
            {trimmedReason.length}/{MAX_REASON_LENGTH}
          </p>
        </div>

        <DialogFooter>
          <Button type="button" variant="outline" onClick={onCancel} disabled={pending}>
            Cancel
          </Button>
          <Button type="button" onClick={handleConfirm} disabled={isInvalid || pending}>
            {pending ? <Loader2 className="animate-spin" /> : null}
            {confirmLabel}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
