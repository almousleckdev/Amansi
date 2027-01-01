import { Button } from "@/components/ui/button";
import type { OrderKind } from "@/lib/orders/order-kind";

const KINDS: { value: OrderKind; label: string }[] = [
  { value: "DELIVERY", label: "Delivery" },
  { value: "TABLE", label: "At the table" },
];

export function OrderKindSwitch({ kind, onChange }: { kind: OrderKind; onChange: (kind: OrderKind) => void }) {
  return (
    <div role="group" aria-label="Type of order" className="flex gap-1">
      {KINDS.map(({ value, label }) => (
        <Button
          key={value}
          type="button"
          size="sm"
          variant={kind === value ? "secondary" : "ghost"}
          aria-pressed={kind === value}
          onClick={() => onChange(value)}
        >
          {label}
        </Button>
      ))}
    </div>
  );
}
