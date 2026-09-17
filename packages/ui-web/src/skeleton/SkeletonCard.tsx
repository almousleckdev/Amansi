import { Skeleton } from "./Skeleton";
import { SkeletonText } from "./SkeletonText";

export function SkeletonCard() {
  return (
    <div className="flex flex-col gap-3 rounded-lg border border-amansi-surface-muted p-4">
      <Skeleton height="8rem" radius="0.75rem" />
      <SkeletonText lines={2} lastLineWidth="40%" />
    </div>
  );
}
