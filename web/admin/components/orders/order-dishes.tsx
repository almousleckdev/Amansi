import { DetailSection } from "@/components/detail/detail-parts";
import type { OrderLine } from "@/lib/orders/order-line";
import { formatMoney } from "@/lib/orders/presentation";

export function OrderDishes({ lines }: { lines: OrderLine[] }) {
  return (
    <DetailSection title="Dishes">
      {lines.map((line) => (
        <div key={line.id} className="flex items-start gap-3 border-b py-2 text-sm last:border-b-0">
          <div className="flex-1">
            <p className="font-medium">
              {line.quantity} × {line.productName}
            </p>
            {line.options.length > 0 ? (
              <p className="text-xs text-muted-foreground">{line.options.map((option) => option.name).join(", ")}</p>
            ) : null}
          </div>
          <span className="font-medium">{formatMoney(line.lineTotal)}</span>
        </div>
      ))}
    </DetailSection>
  );
}
