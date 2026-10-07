import { Label } from "@/components/ui/label";

export function ResubmissionOption({
  id,
  audience,
  allow,
  onChange,
}: {
  id: string;
  audience: string;
  allow: boolean;
  onChange: (allow: boolean) => void;
}) {
  return (
    <div className="flex items-start gap-3 rounded-lg border p-3">
      <input
        id={id}
        type="checkbox"
        className="mt-0.5 size-4 accent-[var(--primary)]"
        checked={allow}
        onChange={(event) => onChange(event.target.checked)}
      />
      <div className="flex flex-col gap-1">
        <Label htmlFor={id}>Allow the {audience} to correct and resubmit</Label>
        <p className="text-xs text-muted-foreground">
          {allow
            ? `They keep their account, see your reason, fix the details or documents and send the application again for review.`
            : `Final decision. The ${audience} will see your reason but cannot resubmit. Use this for fraud or clear ineligibility.`}
        </p>
      </div>
    </div>
  );
}
