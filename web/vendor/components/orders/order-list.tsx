import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { OrderStatusBadge } from "@/components/orders/order-status-badge";
import { RespondCountdown } from "@/components/orders/respond-countdown";
import { formatMoney } from "@/lib/menu/format";
import type { VendorOrder } from "@/lib/orders/types";

function itemsSummary(order: VendorOrder): string {
  const totalQuantity = order.lines.reduce((sum, line) => sum + line.quantity, 0);
  const firstProductName = order.lines[0]?.productName ?? "";
  const unit = totalQuantity === 1 ? "item" : "items";
  return `${totalQuantity} ${unit} · ${firstProductName}`;
}

type OrderListProps = {
  orders: VendorOrder[];
  onSelect: (order: VendorOrder) => void;
};

export function OrderList({ orders, onSelect }: OrderListProps) {
  return (
    <div className="rounded-lg border">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Reference</TableHead>
            <TableHead>Location</TableHead>
            <TableHead>Items</TableHead>
            <TableHead>Subtotal</TableHead>
            <TableHead>Status</TableHead>
            <TableHead>Respond by</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {orders.map((order) => (
            <TableRow key={order.id} className="cursor-pointer" onClick={() => onSelect(order)}>
              <TableCell className="font-medium">{order.reference}</TableCell>
              <TableCell>{order.location.name}</TableCell>
              <TableCell className="text-muted-foreground">{itemsSummary(order)}</TableCell>
              <TableCell>{formatMoney(order.subtotal)}</TableCell>
              <TableCell>
                <OrderStatusBadge status={order.status} />
              </TableCell>
              <TableCell>{order.status === "PLACED" && order.respondBy ? <RespondCountdown respondBy={order.respondBy} /> : null}</TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}
