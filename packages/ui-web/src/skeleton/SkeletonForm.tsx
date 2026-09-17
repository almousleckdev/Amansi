import { Skeleton } from "./Skeleton";

export type SkeletonFormProps = {
  fields?: number;
};

export function SkeletonForm({ fields = 3 }: SkeletonFormProps) {
  return (
    <div className="flex flex-col gap-4">
      {Array.from({ length: fields }).map((_, index) => (
        <div key={index} className="flex flex-col gap-2">
          <Skeleton height="0.75rem" width="30%" />
          <Skeleton height="2.5rem" radius="0.5rem" />
        </div>
      ))}
    </div>
  );
}
