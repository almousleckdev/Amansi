import { TriangleAlert } from "lucide-react";
import { Button } from "@/components/ui/button";

type ErrorStateProps = {
  message?: string;
  traceId?: string;
  onRetry?: () => void;
};

export function ErrorState({ message, traceId, onRetry }: ErrorStateProps) {
  return (
    <div className="flex flex-1 flex-col items-center justify-center gap-3 py-16 text-center">
      <TriangleAlert className="size-8 text-destructive" />
      <div className="space-y-1">
        <h2 className="text-sm font-medium">Something went wrong. Please try again.</h2>
        {message ? <p className="text-sm text-muted-foreground">{message}</p> : null}
        {traceId ? <p className="text-xs text-muted-foreground">Reference: {traceId}</p> : null}
      </div>
      {onRetry ? (
        <Button variant="outline" size="sm" onClick={onRetry}>
          Try again
        </Button>
      ) : null}
    </div>
  );
}
