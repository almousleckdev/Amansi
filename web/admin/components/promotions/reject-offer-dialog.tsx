"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { actOnOffer } from "@/lib/promotions/queries";
import { ApiError } from "@/types/api-error";

type RejectOfferDialogProps = {
  resource: "promotions" | "coupons";
  id: string;
  title: string;
  queryKey: readonly string[];
  onClose: () => void;
};

export function RejectOfferDialog({ resource, id, title, queryKey, onClose }: RejectOfferDialogProps) {
  const queryClient = useQueryClient();
  const [reason, setReason] = useState("");

  const mutation = useMutation({
    mutationFn: () => actOnOffer(resource, id, "reject", { reason: reason.trim() }),
    onSuccess: async () => {
      toast.success("Refused. The restaurant can see the reason.");
      await queryClient.invalidateQueries({ queryKey });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not refuse this offer."),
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
            <DialogTitle>Refuse {title}</DialogTitle>
            <DialogDescription>The restaurant sees your reason, can change the offer and send it again.</DialogDescription>
          </DialogHeader>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="reject-offer-reason">Reason</Label>
            <Textarea id="reject-offer-reason" rows={3} maxLength={500} value={reason} onChange={(event) => setReason(event.target.value)} />
          </div>
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" variant="destructive" disabled={mutation.isPending || reason.trim() === ""}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Refuse
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
