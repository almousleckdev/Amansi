"use client";

import { LedgerView, type LedgerFilter } from "@/components/finance/ledger-view";

const FILTERS: LedgerFilter[] = [
  { id: "all", label: "All", statuses: [] },
  { id: "paid", label: "Paid", statuses: ["CAPTURED"] },
  { id: "refunds", label: "Refunds", statuses: ["REFUND_PENDING", "REFUNDED", "REFUND_FAILED"] },
  { id: "unpaid", label: "Unpaid or failed", statuses: ["PENDING", "FAILED"] },
];

export function TransactionsPage() {
  return (
    <LedgerView
      title="Transactions"
      description="Every customer payment on the platform, with its restaurant and the commission Naddina earned."
      filters={FILTERS}
      emptyTitle="No transactions"
      emptyDescription="Payments appear here as soon as customers pay. Try another period or filter."
    />
  );
}
