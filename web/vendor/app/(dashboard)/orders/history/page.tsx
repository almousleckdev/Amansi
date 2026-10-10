import { OrdersPage } from "@/components/orders/orders-page";
import { HISTORY_STATUSES } from "@/lib/orders/status";

export default function Page() {
  return (
    <OrdersPage
      title="Order History"
      statuses={HISTORY_STATUSES}
      defaultSort="newest"
      emptyTitle="No order history"
      emptyDescription="Rejected and cancelled orders will appear here."
    />
  );
}
