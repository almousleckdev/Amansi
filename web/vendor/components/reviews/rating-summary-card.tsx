import { StarRating } from "@/components/reviews/star-rating";
import { formatDecimal } from "@/lib/analytics/format";
import type { RatingSummary } from "@/lib/reviews/rating-summary";

export function RatingSummaryCard({ summary }: { summary: RatingSummary }) {
  return (
    <section aria-label="Rating summary" className="flex flex-col gap-5 rounded-2xl border bg-card p-5 sm:flex-row sm:items-center">
      <div className="flex shrink-0 flex-col items-start gap-1 sm:w-40">
        <p className="font-display text-5xl font-semibold leading-none tabular-nums">
          {summary.count === 0 ? "–" : formatDecimal(summary.average, 1)}
        </p>
        <StarRating value={Math.round(summary.average)} />
        <p className="text-sm text-muted-foreground">
          {summary.count === 1 ? "1 review" : `${summary.count} reviews`}
        </p>
      </div>

      <ul className="flex flex-1 flex-col gap-1.5">
        {[5, 4, 3, 2, 1].map((stars) => {
          const count = summary.distribution[String(stars)] ?? 0;
          const share = summary.count === 0 ? 0 : (count / summary.count) * 100;
          return (
            <li key={stars} className="flex items-center gap-3 text-sm">
              <span className="w-12 shrink-0 text-muted-foreground tabular-nums">{stars} star{stars === 1 ? "" : "s"}</span>
              <span className="h-2 flex-1 overflow-hidden rounded-full bg-muted" aria-hidden>
                <span className="block h-full rounded-full bg-attention" style={{ width: `${share}%` }} />
              </span>
              <span className="w-8 shrink-0 text-right tabular-nums">{count}</span>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
