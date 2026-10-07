"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { REPORTS_KEY, REVIEWS_KEY, resolveReport } from "@/lib/reviews/queries";
import type { ReportResolution } from "@/lib/reviews/report-resolution";
import type { ReviewReport } from "@/lib/reviews/review-report";
import { ApiError } from "@/types/api-error";

type ResolveReportDialogProps = {
  report: ReviewReport;
  resolution: ReportResolution;
  onClose: () => void;
};

export function ResolveReportDialog({ report, resolution, onClose }: ResolveReportDialogProps) {
  const queryClient = useQueryClient();
  const [note, setNote] = useState("");
  const hides = resolution === "HIDE_REVIEW";

  const mutation = useMutation({
    mutationFn: () => resolveReport(report.id, resolution, note),
    onSuccess: async () => {
      toast.success(hides ? "Review hidden and reports closed." : "Report dismissed.");
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: REPORTS_KEY }),
        queryClient.invalidateQueries({ queryKey: REVIEWS_KEY }),
      ]);
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not handle the report."),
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
            <DialogTitle>{hides ? "Hide the reported review" : "Dismiss this report"}</DialogTitle>
            <DialogDescription>
              {hides
                ? `The review by ${report.reviewerName} is hidden from the app and every open report on it is closed.`
                : "The review stays visible. This report is closed."}
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="resolve-note">Note (optional)</Label>
            <Textarea id="resolve-note" rows={3} maxLength={500} value={note} onChange={(event) => setNote(event.target.value)} />
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" variant={hides ? "destructive" : "default"} disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {hides ? "Hide review" : "Dismiss report"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
