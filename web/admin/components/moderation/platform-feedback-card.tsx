import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { StarRating } from "@/components/moderation/star-rating";
import {
  AUTHOR_TYPE_LABELS,
  FEEDBACK_KIND_LABELS,
  FEEDBACK_STATUS_LABELS,
  FEEDBACK_TOPIC_LABELS,
  formatReviewDate,
} from "@/lib/reviews/presentation";
import type { PlatformFeedback } from "@/lib/reviews/platform-feedback";

type PlatformFeedbackCardProps = {
  feedback: PlatformFeedback;
  canModerate: boolean;
  onClose: (feedback: PlatformFeedback, outcome: "RESOLVED" | "DISMISSED") => void;
};

export function PlatformFeedbackCard({ feedback, canModerate, onClose }: PlatformFeedbackCardProps) {
  const actionable = feedback.kind !== "REVIEW" && feedback.status === "OPEN";

  return (
    <article className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
      <header className="flex flex-wrap items-center gap-2">
        <Badge variant={feedback.kind === "ISSUE" && feedback.status === "OPEN" ? "destructive" : "secondary"}>
          {FEEDBACK_KIND_LABELS[feedback.kind]}
        </Badge>
        <span className="text-sm font-medium">{feedback.authorLabel}</span>
        <span className="text-xs text-muted-foreground">
          {AUTHOR_TYPE_LABELS[feedback.authorType]} · {FEEDBACK_TOPIC_LABELS[feedback.topic]} · {formatReviewDate(feedback.createdAt)}
        </span>
        {feedback.rating !== null ? <StarRating value={feedback.rating} className="ml-auto" /> : null}
      </header>

      <p className="text-sm">{feedback.message ?? "No comment."}</p>

      {feedback.kind !== "REVIEW" && feedback.status !== "OPEN" ? (
        <p className="text-xs text-muted-foreground">
          {FEEDBACK_STATUS_LABELS[feedback.status]}
          {feedback.resolutionNote ? ` · ${feedback.resolutionNote}` : ""}
        </p>
      ) : null}

      {canModerate && actionable ? (
        <footer className="flex flex-wrap gap-2">
          <Button size="sm" onClick={() => onClose(feedback, "RESOLVED")}>
            Mark resolved
          </Button>
          <Button size="sm" variant="outline" onClick={() => onClose(feedback, "DISMISSED")}>
            Dismiss
          </Button>
        </footer>
      ) : null}
    </article>
  );
}
