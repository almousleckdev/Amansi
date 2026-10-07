"use client";

import { LedgerView, type LedgerFilter } from "@/components/finance/ledger-view";

const FILTERS: LedgerFilter[] = [
  { id: "all", label: "All refunds", statuses: ["REFUND_PENDING", "REFUNDED", "REFUND_FAILED"] },
  { id: "failed", label: "Failed", statuses: ["REFUND_FAILED"] },
  { id: "pending", label: "In progress", statuses: ["REFUND_PENDING"] },
  { id: "done", label: "Refunded", statuses: ["REFUNDED"] },
];

export function RefundsPage() {
  return (
    <LedgerView
      title="Refunds"
      description="Money returned to customers when a paid order is cancelled or rejected. Retry the ones that failed."
      filters={FILTERS}
      emptyTitle="No refunds"
      emptyDescription="Refunds appear here when a paid order is cancelled or rejected. Try another period or filter."
      allowRefundRetry
    />
  );
}
