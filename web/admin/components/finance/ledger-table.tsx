"use client";

import { Button } from "@/components/ui/button";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { PaymentStatusChip } from "@/components/analytics/payment-status-chip";
import { formatFranc } from "@/lib/analytics/format";
import type { AdminTransaction } from "@/lib/analytics/admin-transaction";

const DATE_TIME = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit", timeZone: "UTC" });

type LedgerTableProps = {
  items: AdminTransaction[];
  onSelect: (orderId: string) => void;
  onRetryRefund?: (paymentId: string) => void;
  retryingPaymentId?: string | null;
};

export function LedgerTable({ items, onSelect, onRetryRefund, retryingPaymentId }: LedgerTableProps) {
  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Date</TableHead>
            <TableHead>Order</TableHead>
            <TableHead>Restaurant</TableHead>
            <TableHead className="text-right">Customer paid</TableHead>
            <TableHead className="text-right">Commission</TableHead>
            <TableHead>Status</TableHead>
            {onRetryRefund ? <TableHead className="text-right">Action</TableHead> : null}
          </TableRow>
        </TableHeader>
        <TableBody>
          {items.map((transaction) => (
            <TableRow key={transaction.paymentId} className="cursor-pointer" onClick={() => onSelect(transaction.orderId)}>
              <TableCell className="text-muted-foreground tabular-nums">
                {DATE_TIME.format(new Date(transaction.capturedAt ?? transaction.createdAt))}
              </TableCell>
              <TableCell>
                <span className="block font-medium">{transaction.orderReference ?? "—"}</span>
                <span className="block font-mono text-xs text-muted-foreground">{transaction.providerReference}</span>
              </TableCell>
              <TableCell>{transaction.businessName ?? "—"}</TableCell>
              <TableCell className="text-right font-medium tabular-nums">{formatFranc(transaction.amount)}</TableCell>
              <TableCell className="text-right text-muted-foreground tabular-nums">{formatFranc(transaction.serviceFee)}</TableCell>
              <TableCell>
                <PaymentStatusChip status={transaction.status} />
              </TableCell>
              {onRetryRefund ? (
                <TableCell className="text-right">
                  {transaction.status === "REFUND_FAILED" ? (
                    <Button
                      size="sm"
                      variant="outline"
                      disabled={retryingPaymentId === transaction.paymentId}
                      onClick={(event) => {
                        event.stopPropagation();
                        onRetryRefund(transaction.paymentId);
                      }}
                    >
                      Retry refund
                    </Button>
                  ) : null}
                </TableCell>
              ) : null}
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}
