import { Check } from "lucide-react";
import { cn } from "@/lib/utils";
import type { OrderStatus } from "@/lib/orders/order-status";
import type { VendorOrder } from "@/lib/orders/vendor-order";

type Step = { key: string; label: string; at: string | null; tone: "done" | "stop" | "next" };

const TIME = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit", timeZone: "UTC" });

const FORWARD: { status: OrderStatus; label: string; read: (order: VendorOrder) => string | null }[] = [
  { status: "PLACED", label: "Paid", read: (order) => order.paidAt },
  { status: "ACCEPTED", label: "Accepted", read: (order) => order.acceptedAt },
  { status: "PREPARING", label: "Preparing", read: (order) => order.preparingAt },
  { status: "READY_FOR_PICKUP", label: "Ready for pickup", read: (order) => order.readyAt },
  { status: "DELIVERED", label: "Delivered", read: (order) => order.deliveredAt },
];

export function timelineSteps(order: VendorOrder): Step[] {
  const steps: Step[] = [{ key: "placed", label: "Order placed", at: order.placedAt, tone: "done" }];
  const closedAt = order.rejectedAt ?? order.cancelledAt;
  const closedLabel = order.rejectedAt ? "Rejected" : "Cancelled";

  for (const step of FORWARD) {
    const at = step.read(order);
    if (at !== null) {
      steps.push({ key: step.status, label: step.label, at, tone: "done" });
    } else if (closedAt === null) {
      steps.push({ key: step.status, label: step.label, at: null, tone: "next" });
    }
  }
  if (closedAt !== null) {
    steps.push({ key: "closed", label: closedLabel, at: closedAt, tone: "stop" });
  }
  return steps;
}

export function OrderTimeline({ order }: { order: VendorOrder }) {
  const steps = timelineSteps(order);
  return (
    <ol className="flex flex-col" aria-label="Order progress">
      {steps.map((step, index) => (
        <li key={step.key} className="relative flex gap-3 pb-5 last:pb-0">
          {index < steps.length - 1 ? (
            <span aria-hidden className={cn("absolute top-5 bottom-0 left-[9px] w-px", step.tone === "next" ? "bg-border" : "bg-viz-1/40")} />
          ) : null}
          <span
            aria-hidden
            className={cn(
              "z-10 mt-0.5 flex size-5 shrink-0 items-center justify-center rounded-full border-2",
              step.tone === "done" && "border-viz-1 bg-viz-1 text-white",
              step.tone === "stop" && "border-viz-negative bg-viz-negative text-white",
              step.tone === "next" && "border-border bg-card",
            )}
          >
            {step.tone === "next" ? null : <Check className="size-3" />}
          </span>
          <div className="flex flex-1 items-baseline justify-between gap-3">
            <p className={cn("text-sm", step.tone === "next" ? "text-muted-foreground" : "font-medium")}>{step.label}</p>
            <p className="text-xs text-muted-foreground tabular-nums">{step.at ? TIME.format(new Date(step.at)) : "Not yet"}</p>
          </div>
        </li>
      ))}
    </ol>
  );
}
