import { Skeleton } from "./Skeleton";

export type SkeletonTextProps = {
  lines?: number;
  lastLineWidth?: string | number;
};

export function SkeletonText({ lines = 2, lastLineWidth = "60%" }: SkeletonTextProps) {
  return (
    <div className="flex flex-col gap-2">
      {Array.from({ length: lines }).map((_, index) => (
        <Skeleton
          key={index}
          height="0.875rem"
          width={index === lines - 1 ? lastLineWidth : "100%"}
        />
      ))}
    </div>
  );
}
