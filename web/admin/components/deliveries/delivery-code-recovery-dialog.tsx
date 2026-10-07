"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { DELIVERIES_KEY, forceCompleteDelivery, unlockDeliveryCode } from "@/lib/deliveries/queries";
import { RECOVERY_COPY, type DeliveryCodeRecovery } from "@/lib/deliveries/delivery-code-recovery";
import type { AdminDelivery } from "@/lib/deliveries/admin-delivery";
import { ApiError } from "@/types/api-error";

type DeliveryCodeRecoveryDialogProps = {
  delivery: AdminDelivery;
  recovery: DeliveryCodeRecovery;
  onClose: () => void;
};

export function DeliveryCodeRecoveryDialog({ delivery, recovery, onClose }: DeliveryCodeRecoveryDialogProps) {
  const queryClient = useQueryClient();
  const [reason, setReason] = useState("");
  const copy = RECOVERY_COPY[recovery];

  const mutation = useMutation({
    mutationFn: () =>
      recovery === "unlock"
        ? unlockDeliveryCode(delivery.id, reason.trim())
        : forceCompleteDelivery(delivery.id, reason.trim()),
    onSuccess: async () => {
      toast.success(copy.success);
      await queryClient.invalidateQueries({ queryKey: DELIVERIES_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : copy.failure),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            mutation.mutate();
          }}
          className="flex flex-col gap-4"
        >
          <DialogHeader>
            <DialogTitle>{copy.title}</DialogTitle>
            <DialogDescription>{copy.description(delivery.orderReference)}</DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="recovery-reason">Reason (kept in the audit log)</Label>
            <Textarea
              id="recovery-reason"
              value={reason}
              maxLength={500}
              onChange={(event) => setReason(event.target.value)}
              placeholder="For example: the customer confirmed receipt by phone"
              autoFocus
            />
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button
              type="submit"
              variant={recovery === "force-complete" ? "destructive" : "default"}
              disabled={mutation.isPending || reason.trim() === ""}
            >
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {copy.confirm}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
