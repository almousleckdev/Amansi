"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { REPORTS_KEY, REVIEWS_KEY, hideReview } from "@/lib/reviews/queries";
import type { AdminReview } from "@/lib/reviews/admin-review";
import { ApiError } from "@/types/api-error";

type HideReviewDialogProps = {
  review: AdminReview;
  onClose: () => void;
};

export function HideReviewDialog({ review, onClose }: HideReviewDialogProps) {
  const queryClient = useQueryClient();
  const [reason, setReason] = useState("");

  const mutation = useMutation({
    mutationFn: () => hideReview(review.id, reason.trim()),
    onSuccess: async () => {
      toast.success("Review hidden.");
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: REVIEWS_KEY }),
        queryClient.invalidateQueries({ queryKey: REPORTS_KEY }),
      ]);
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not hide the review."),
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
            <DialogTitle>Hide this review</DialogTitle>
            <DialogDescription>
              The review by {review.reviewerName} for {review.businessName} disappears from the app and from the restaurant&rsquo;s
              rating. You can restore it later.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="hide-reason">Reason</Label>
            <Textarea
              id="hide-reason"
              rows={3}
              maxLength={500}
              value={reason}
              onChange={(event) => setReason(event.target.value)}
              placeholder="For example: abusive language, advertising, not a real order."
            />
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" variant="destructive" disabled={mutation.isPending || reason.trim() === ""}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Hide review
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
