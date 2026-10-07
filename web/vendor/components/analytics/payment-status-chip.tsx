import { CheckCircle2, Clock, RotateCcw, XCircle } from "lucide-react";
import { cn } from "@/lib/utils";
import type { PaymentStatus } from "@/lib/analytics/payment-status";

type Presentation = { label: string; tone: string; Icon: typeof CheckCircle2 };

const PRESENTATION: Record<PaymentStatus, Presentation> = {
  CAPTURED: { label: "Paid", tone: "bg-success/10 text-success", Icon: CheckCircle2 },
  REFUNDED: { label: "Refunded", tone: "bg-muted text-foreground", Icon: RotateCcw },
  REFUND_PENDING: { label: "Refund in progress", tone: "bg-muted text-muted-foreground", Icon: Clock },
  REFUND_FAILED: { label: "Refund in progress", tone: "bg-muted text-muted-foreground", Icon: Clock },
  PENDING: { label: "Awaiting payment", tone: "bg-muted text-muted-foreground", Icon: Clock },
  FAILED: { label: "Payment failed", tone: "bg-destructive/10 text-destructive", Icon: XCircle },
};

export function paymentStatusLabel(status: PaymentStatus): string {
  return PRESENTATION[status].label;
}

export function PaymentStatusChip({ status }: { status: PaymentStatus }) {
  const { label, tone, Icon } = PRESENTATION[status];
  return (
    <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-medium", tone)}>
      <Icon className="size-3.5" aria-hidden />
      {label}
    </span>
  );
}
