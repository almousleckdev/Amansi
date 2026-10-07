"use client";

import { useState } from "react";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { DEFAULT_PREPARATION_MINUTES, PREPARATION_MINUTE_OPTIONS } from "@/lib/orders/preparation";
import { cn } from "@/lib/utils";

type PreparationTimeDialogProps = {
  open: boolean;
  title: string;
  confirmLabel: string;
  onConfirm: (minutes: number) => Promise<void> | void;
  onCancel: () => void;
  pending: boolean;
};

export function PreparationTimeDialog({ open, title, confirmLabel, onConfirm, onCancel, pending }: PreparationTimeDialogProps) {
  const [minutes, setMinutes] = useState<number>(DEFAULT_PREPARATION_MINUTES);

  return (
    <Dialog open={open} onOpenChange={(next) => !next && onCancel()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          <DialogDescription>The customer sees an estimated arrival based on this time.</DialogDescription>
        </DialogHeader>

        <div role="radiogroup" aria-label="Preparation time" className="grid grid-cols-3 gap-2">
          {PREPARATION_MINUTE_OPTIONS.map((option) => (
            <Button
              key={option}
              type="button"
              role="radio"
              aria-checked={option === minutes}
              variant={option === minutes ? "default" : "outline"}
              className={cn("h-12")}
              onClick={() => setMinutes(option)}
            >
              {option} min
            </Button>
          ))}
        </div>

        <DialogFooter>
          <Button type="button" variant="outline" onClick={onCancel} disabled={pending}>
            Cancel
          </Button>
          <Button type="button" onClick={() => void onConfirm(minutes)} disabled={pending}>
            {pending ? <Loader2 className="animate-spin" /> : null}
            {confirmLabel}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
