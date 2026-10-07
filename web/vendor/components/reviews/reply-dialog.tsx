"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { REVIEWS_KEY, replyToReview } from "@/lib/reviews/queries";
import type { VendorReview } from "@/lib/reviews/vendor-review";
import { ApiError } from "@/types/api-error";

const MAX_LENGTH = 1000;

type ReplyDialogProps = {
  review: VendorReview;
  onClose: () => void;
};

export function ReplyDialog({ review, onClose }: ReplyDialogProps) {
  const queryClient = useQueryClient();
  const [body, setBody] = useState(review.reply?.body ?? "");

  const mutation = useMutation({
    mutationFn: () => replyToReview(review.id, body.trim()),
    onSuccess: async () => {
      toast.success(review.reply ? "Reply updated." : "Reply published.");
      await queryClient.invalidateQueries({ queryKey: REVIEWS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save your reply."),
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
            <DialogTitle>{review.reply ? "Edit your reply" : "Reply to this review"}</DialogTitle>
            <DialogDescription>
              {review.reviewerName} gave {review.rating} {review.rating === 1 ? "star" : "stars"}. Your reply is public and appears under
              their review.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="review-reply">Your reply</Label>
            <Textarea
              id="review-reply"
              rows={5}
              maxLength={MAX_LENGTH}
              value={body}
              onChange={(event) => setBody(event.target.value)}
              placeholder="Thank the customer, or explain what you are doing about the problem."
            />
            <p className="text-xs text-muted-foreground">
              {body.length} / {MAX_LENGTH}
            </p>
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || body.trim() === ""}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {review.reply ? "Save reply" : "Publish reply"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
