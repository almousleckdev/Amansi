import { Flag, MessageSquareReply } from "lucide-react";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { StarRating } from "@/components/reviews/star-rating";
import { VisitMarksList } from "@/components/reviews/visit-marks-list";
import { REVIEW_KIND_LABELS, formatReviewDate } from "@/lib/reviews/presentation";
import type { VendorReview } from "@/lib/reviews/vendor-review";
import { cn } from "@/lib/utils";

type ReviewCardProps = {
  review: VendorReview;
  canRespond: boolean;
  onReply: (review: VendorReview) => void;
  onReport: (review: VendorReview) => void;
};

export function ReviewCard({ review, canRespond, onReply, onReport }: ReviewCardProps) {
  const initial = review.reviewerName.trim().charAt(0).toUpperCase() || "?";

  return (
    <article className={cn("flex flex-col gap-3 rounded-2xl border bg-card p-4", review.hidden && "opacity-70")}>
      <header className="flex items-start gap-3">
        <Avatar className="size-10">
          {review.reviewerAvatarUrl ? <AvatarImage src={review.reviewerAvatarUrl} alt={`${review.reviewerName} profile photo`} /> : null}
          <AvatarFallback>{initial}</AvatarFallback>
        </Avatar>
        <div className="min-w-0 flex-1">
          <p className="truncate font-medium">{review.reviewerName}</p>
          <p className="truncate text-xs text-muted-foreground">
            {REVIEW_KIND_LABELS[review.kind]}, {review.locationName} · {formatReviewDate(review.createdAt)}
          </p>
        </div>
        <StarRating value={review.rating} />
      </header>

      {review.hidden ? (
        <Badge variant="secondary" className="self-start">
          Removed by Naddina
        </Badge>
      ) : null}

      <VisitMarksList marks={review.marks} />

      {review.comment ? <p className="text-sm">{review.comment}</p> : <p className="text-sm text-muted-foreground">No comment.</p>}

      {review.reply ? (
        <div className="rounded-xl bg-muted/60 p-3 text-sm">
          <p className="mb-1 text-xs font-medium text-muted-foreground">Your reply · {formatReviewDate(review.reply.repliedAt)}</p>
          <p>{review.reply.body}</p>
        </div>
      ) : null}

      {canRespond && !review.hidden ? (
        <footer className="flex flex-wrap gap-2">
          <Button size="sm" variant={review.reply ? "outline" : "default"} onClick={() => onReply(review)}>
            <MessageSquareReply className="size-4" />
            {review.reply ? "Edit reply" : "Reply"}
          </Button>
          <Button size="sm" variant="ghost" disabled={review.reportedByYou} onClick={() => onReport(review)}>
            <Flag className="size-4" />
            {review.reportedByYou ? "Reported" : "Report"}
          </Button>
        </footer>
      ) : null}
    </article>
  );
}
