"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { FEEDBACK_KEY, closeFeedback } from "@/lib/reviews/queries";
import type { PlatformFeedback } from "@/lib/reviews/platform-feedback";
import { ApiError } from "@/types/api-error";

type CloseFeedbackDialogProps = {
  feedback: PlatformFeedback;
  outcome: "RESOLVED" | "DISMISSED";
  onClose: () => void;
};

export function CloseFeedbackDialog({ feedback, outcome, onClose }: CloseFeedbackDialogProps) {
  const queryClient = useQueryClient();
  const [note, setNote] = useState("");
  const resolves = outcome === "RESOLVED";

  const mutation = useMutation({
    mutationFn: () => closeFeedback(feedback.id, outcome, note),
    onSuccess: async () => {
      toast.success(resolves ? "Marked as resolved." : "Dismissed.");
      await queryClient.invalidateQueries({ queryKey: FEEDBACK_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not close this feedback."),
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
            <DialogTitle>{resolves ? "Mark as resolved" : "Dismiss this feedback"}</DialogTitle>
            <DialogDescription>
              {resolves ? "Use this once the issue is fixed or the idea is planned." : "Use this when there is nothing to act on."}
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="close-feedback-note">Note (optional)</Label>
            <Textarea id="close-feedback-note" rows={3} maxLength={500} value={note} onChange={(event) => setNote(event.target.value)} />
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {resolves ? "Mark resolved" : "Dismiss"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
