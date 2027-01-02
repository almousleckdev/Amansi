import { Eye, EyeOff, Flag } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { StarRating } from "@/components/moderation/star-rating";
import { VisitMarksList } from "@/components/moderation/visit-marks-list";
import { REVIEW_KIND_LABELS, formatReviewDate } from "@/lib/reviews/presentation";
import type { AdminReview } from "@/lib/reviews/admin-review";
import type { ReviewsAbout } from "@/lib/reviews/reviews-about";
import { cn } from "@/lib/utils";

type ReviewModerationCardProps = {
  review: AdminReview;
  about: ReviewsAbout;
  canModerate: boolean;
  onHide: (review: AdminReview) => void;
  onRestore: (review: AdminReview) => void;
};

export function ReviewModerationCard({ review, about, canModerate, onHide, onRestore }: ReviewModerationCardProps) {
  const riderView = about === "RIDER";
  const headlineRating = riderView ? (review.driverRating ?? review.rating) : review.rating;
  const headlineComment = riderView ? review.driverComment : review.comment;

  return (
    <article className={cn("flex flex-col gap-3 rounded-2xl border bg-card p-4", review.hidden && "bg-muted/40")}>
      <header className="flex flex-wrap items-start gap-3">
        <div className="min-w-0 flex-1">
          <p className="font-medium">
            {review.reviewerName} <span className="font-normal text-muted-foreground">on {review.businessName}</span>
          </p>
          <p className="text-xs text-muted-foreground">
            {REVIEW_KIND_LABELS[review.kind]}, {review.locationName} · {formatReviewDate(review.createdAt)}
          </p>
        </div>
        <StarRating value={headlineRating} />
      </header>

      <div className="flex flex-wrap gap-2">
        {review.hidden ? <Badge variant="secondary">Hidden</Badge> : null}
        {review.openReports > 0 ? (
          <Badge variant="destructive" className="gap-1">
            <Flag className="size-3" />
            {review.openReports === 1 ? "1 report" : `${review.openReports} reports`}
          </Badge>
        ) : null}
      </div>

      {riderView ? null : <VisitMarksList marks={review.marks} />}

      {headlineComment ? <p className="text-sm">{headlineComment}</p> : <p className="text-sm text-muted-foreground">No comment.</p>}

      {riderView ? (
        <p className="text-xs text-muted-foreground">
          The restaurant was rated {review.rating} out of 5{review.comment ? `: ${review.comment}` : "."}
        </p>
      ) : review.driverRating !== null ? (
        <p className="text-xs text-muted-foreground">
          Rider rated {review.driverRating} out of 5{review.driverComment ? `: ${review.driverComment}` : "."}
        </p>
      ) : null}

      {review.reply ? (
        <div className="rounded-xl bg-muted/60 p-3 text-sm">
          <p className="mb-1 text-xs font-medium text-muted-foreground">Restaurant reply · {formatReviewDate(review.reply.repliedAt)}</p>
          <p>{review.reply.body}</p>
        </div>
      ) : null}

      {review.hidden && review.hiddenReason ? (
        <p className="rounded-xl border border-destructive/30 bg-destructive/5 p-3 text-sm">
          <span className="font-medium">Hidden because:</span> {review.hiddenReason}
        </p>
      ) : null}

      {canModerate ? (
        <footer>
          {review.hidden ? (
            <Button size="sm" variant="outline" onClick={() => onRestore(review)}>
              <Eye className="size-4" />
              Restore
            </Button>
          ) : (
            <Button size="sm" variant="outline" onClick={() => onHide(review)}>
              <EyeOff className="size-4" />
              Hide
            </Button>
          )}
        </footer>
      ) : null}
    </article>
  );
}
