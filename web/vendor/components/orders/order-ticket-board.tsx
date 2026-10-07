import { OrderTicket } from "@/components/orders/order-ticket";
import type { VendorOrder } from "@/lib/orders/vendor-order";

type OrderTicketBoardProps = {
  orders: VendorOrder[];
  onSelect: (order: VendorOrder) => void;
};

export function OrderTicketBoard({ orders, onSelect }: OrderTicketBoardProps) {
  return (
    <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
      {orders.map((order) => (
        <OrderTicket key={order.id} order={order} onSelect={onSelect} />
      ))}
    </div>
  );
}
