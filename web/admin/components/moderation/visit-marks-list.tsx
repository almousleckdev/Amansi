import { StarRating } from "@/components/moderation/star-rating";
import { VISIT_MARK_LABELS } from "@/lib/reviews/presentation";
import type { VisitMarks } from "@/lib/reviews/visit-marks";

const MARKS = Object.keys(VISIT_MARK_LABELS) as (keyof VisitMarks)[];

export function VisitMarksList({ marks }: { marks: VisitMarks | null }) {
  const given = MARKS.flatMap((mark) => {
    const value = marks?.[mark];
    return value ? [{ mark, value }] : [];
  });
  if (given.length === 0) return null;

  return (
    <dl className="flex flex-col gap-1 text-sm">
      {given.map(({ mark, value }) => (
        <div key={mark} className="flex items-center justify-between gap-3">
          <dt>{VISIT_MARK_LABELS[mark]}</dt>
          <dd>
            <StarRating value={value} />
          </dd>
        </div>
      ))}
    </dl>
  );
}
