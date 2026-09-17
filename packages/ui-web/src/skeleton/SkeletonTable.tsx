import { Skeleton } from "./Skeleton";

export type SkeletonTableProps = {
  rows?: number;
  columns?: number;
};

export function SkeletonTable({ rows = 4, columns = 4 }: SkeletonTableProps) {
  return (
    <div className="flex flex-col gap-2">
      {Array.from({ length: rows }).map((_, rowIndex) => (
        <div key={rowIndex} className="flex gap-4">
          {Array.from({ length: columns }).map((_, columnIndex) => (
            <div key={columnIndex} data-testid="skeleton-table-cell" className="flex-1">
              <Skeleton height="1rem" />
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}
