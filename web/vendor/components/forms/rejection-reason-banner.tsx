import { XCircle } from "lucide-react";

export function RejectionReasonBanner({ reason }: { reason: string | null }) {
  return (
    <div role="status" className="rounded-xl border border-destructive/40 bg-destructive/5 p-4">
      <div className="flex items-center gap-2 font-medium text-destructive">
        <XCircle className="size-4" />
        Why the application was not approved
      </div>
      {reason ? <p className="mt-2 text-sm">{reason}</p> : null}
      <p className="mt-2 text-sm text-muted-foreground">
        Fix what is described above, replace any document that was missing or unclear, then resubmit.
      </p>
    </div>
  );
}
