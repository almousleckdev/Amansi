import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";

export function DetailField({ label, value }: { label: string; value: string | null | undefined }) {
  return (
    <div className="flex items-start justify-between gap-4 border-b py-2 text-sm last:border-b-0">
      <span className="text-muted-foreground">{label}</span>
      <span className="text-right font-medium">{value || "—"}</span>
    </div>
  );
}

export function DetailSection({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <section className="rounded-lg border p-4">
      <h3 className="mb-2 text-xs font-semibold tracking-wide text-muted-foreground uppercase">{title}</h3>
      {children}
    </section>
  );
}

export function RejectionReasonNotice({ reason, title = "Rejection reason" }: { reason: string; title?: string }) {
  return (
    <div className="rounded-lg border border-destructive/40 bg-destructive/5 p-3 text-sm">
      <p className="font-medium">{title}</p>
      <p className="mt-1 text-muted-foreground">{reason}</p>
    </div>
  );
}

export function RejectionReasonField({
  id,
  audience,
  label,
  value,
  placeholder,
  onChange,
}: {
  id: string;
  audience: string;
  label?: string;
  value: string;
  placeholder: string;
  onChange: (value: string) => void;
}) {
  return (
    <div className="flex flex-col gap-2">
      <Label htmlFor={id}>{label ?? `Reason shown to the ${audience}`}</Label>
      <Textarea
        id={id}
        value={value}
        onChange={(event) => onChange(event.target.value)}
        maxLength={1000}
        rows={4}
        placeholder={placeholder}
      />
    </div>
  );
}
