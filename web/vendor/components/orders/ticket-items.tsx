import type { OrderLine } from "@/lib/orders/order-line";

const SHOWN_LINES = 3;

export function TicketItems({ lines }: { lines: OrderLine[] }) {
  const shown = lines.slice(0, SHOWN_LINES);
  const hidden = lines.length - shown.length;

  return (
    <ul className="flex flex-col gap-1.5 text-sm">
      {shown.map((line, index) => (
        <li key={index} className="flex gap-2">
          <span className="w-7 shrink-0 font-mono text-xs leading-5 text-muted-foreground tabular-nums">{line.quantity}×</span>
          <span className="min-w-0">
            <span className="block truncate font-medium">{line.productName}</span>
            {line.options.length > 0 ? (
              <span className="block truncate text-xs text-muted-foreground">{line.options.map((option) => option.name).join(", ")}</span>
            ) : null}
          </span>
        </li>
      ))}
      {hidden > 0 ? <li className="pl-9 text-xs text-muted-foreground">+{hidden} more</li> : null}
    </ul>
  );
}
