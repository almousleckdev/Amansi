import { Star } from "lucide-react";
import { cn } from "@/lib/utils";

type StarRatingProps = {
  value: number;
  className?: string;
};

export function StarRating({ value, className }: StarRatingProps) {
  return (
    <span className={cn("inline-flex items-center gap-0.5", className)} role="img" aria-label={`${value} out of 5 stars`}>
      {[1, 2, 3, 4, 5].map((position) => (
        <Star
          key={position}
          aria-hidden
          className={cn("size-4", position <= value ? "fill-attention text-attention" : "text-muted-foreground/40")}
        />
      ))}
    </span>
  );
}
