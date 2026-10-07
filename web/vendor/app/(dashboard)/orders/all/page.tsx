import { OrdersPage } from "@/components/orders/orders-page";
import { ALL_STATUSES } from "@/lib/orders/status";

export default function Page() {
  return (
    <OrdersPage
      title="All Orders"
      description="Every paid order your restaurant has received."
      statuses={ALL_STATUSES}
      defaultSort="newest"
      showStatusFilter
      emptyTitle="No orders yet"
      emptyDescription="Orders will appear here once customers start ordering."
    />
  );
}
