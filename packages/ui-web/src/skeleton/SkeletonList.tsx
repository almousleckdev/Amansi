import { Skeleton } from "./Skeleton";

export type SkeletonListProps = {
  items?: number;
};

export function SkeletonList({ items = 3 }: SkeletonListProps) {
  return (
    <div className="flex flex-col gap-4">
      {Array.from({ length: items }).map((_, index) => (
        <div key={index} data-testid="skeleton-list-row" className="flex items-center gap-3">
          <Skeleton circle width="2.5rem" height="2.5rem" />
          <div className="flex flex-1 flex-col gap-2">
            <Skeleton height="0.875rem" width="70%" />
            <Skeleton height="0.75rem" width="40%" />
          </div>
        </div>
      ))}
    </div>
  );
}
