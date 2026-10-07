import { Skeleton } from "@/components/ui/skeleton";
import { Card } from "@/components/ui/card";
import { ErrorState } from "@/components/feedback/error-state";
import { KpiTileSkeleton } from "@/components/analytics/kpi-tile";
import { ApiError } from "@/types/api-error";

export function ReportLoading({ tiles = 4 }: { tiles?: number }) {
  return (
    <div className="flex flex-col gap-4" aria-busy>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {Array.from({ length: tiles }, (_, index) => (
          <KpiTileSkeleton key={index} />
        ))}
      </div>
      <Card className="gap-3 p-5">
        <Skeleton className="h-5 w-40" />
        <Skeleton className="h-64 w-full" />
      </Card>
    </div>
  );
}

export function ReportError({ error, onRetry }: { error: unknown; onRetry: () => void }) {
  return <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={onRetry} />;
}
