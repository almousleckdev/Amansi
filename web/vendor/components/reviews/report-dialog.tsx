"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { REPORT_REASONS, REPORT_REASON_LABELS } from "@/lib/reviews/presentation";
import { REVIEWS_KEY, reportReview } from "@/lib/reviews/queries";
import type { ReportReason } from "@/lib/reviews/report-reason";
import type { VendorReview } from "@/lib/reviews/vendor-review";
import { ApiError } from "@/types/api-error";

type ReportDialogProps = {
  review: VendorReview;
  onClose: () => void;
};

export function ReportDialog({ review, onClose }: ReportDialogProps) {
  const queryClient = useQueryClient();
  const [reason, setReason] = useState<ReportReason | "">("");
  const [details, setDetails] = useState("");

  const mutation = useMutation({
    mutationFn: () => reportReview(review.id, reason as ReportReason, details),
    onSuccess: async () => {
      toast.success("Thank you. Naddina will look at this review.");
      await queryClient.invalidateQueries({ queryKey: REVIEWS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not send your report."),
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
            <DialogTitle>Report this review</DialogTitle>
            <DialogDescription>
              Naddina checks reported reviews and removes the ones that break its rules. A low rating alone is not a reason to remove a
              review.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="report-reason">What is wrong with it?</Label>
            <Select value={reason} onValueChange={(value) => setReason(value as ReportReason)}>
              <SelectTrigger id="report-reason" className="w-full">
                <SelectValue placeholder="Choose a reason" />
              </SelectTrigger>
              <SelectContent>
                {REPORT_REASONS.map((option) => (
                  <SelectItem key={option} value={option}>
                    {REPORT_REASON_LABELS[option]}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="report-details">More details (optional)</Label>
            <Textarea id="report-details" rows={3} maxLength={500} value={details} onChange={(event) => setDetails(event.target.value)} />
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || reason === ""}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Send report
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
