"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { REFERRALS_KEY } from "@/lib/referrals/queries";
import { ApiError } from "@/types/api-error";

type ReasonDialogProps = {
  title: string;
  description: string;
  confirmLabel: string;
  successMessage: string;
  perform: (reason: string) => Promise<unknown>;
  onClose: () => void;
};

export function ReasonDialog({ title, description, confirmLabel, successMessage, perform, onClose }: ReasonDialogProps) {
  const queryClient = useQueryClient();
  const [reason, setReason] = useState("");

  const mutation = useMutation({
    mutationFn: () => perform(reason.trim()),
    onSuccess: async () => {
      toast.success(successMessage);
      await queryClient.invalidateQueries({ queryKey: REFERRALS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "That did not work."),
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
            <DialogTitle>{title}</DialogTitle>
            <DialogDescription>{description}</DialogDescription>
          </DialogHeader>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="referral-reason">Reason (kept in the audit log)</Label>
            <Textarea id="referral-reason" rows={3} maxLength={200} value={reason} onChange={(event) => setReason(event.target.value)} autoFocus />
          </div>
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" variant="destructive" disabled={mutation.isPending || reason.trim() === ""}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {confirmLabel}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
