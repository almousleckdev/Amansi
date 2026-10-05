import { OrdersPage } from "@/components/orders/orders-page";
import { ACTIVE_STATUSES, NEW_STATUSES, PREPARING_STATUSES, READY_STATUSES } from "@/lib/orders/status";

export default function Page() {
  return (
    <OrdersPage
      title="Active Orders"
      description="Orders to answer, prepare and hand over."
      statuses={ACTIVE_STATUSES}
      defaultSort="oldest"
      tabs={[
        { label: "New", statuses: NEW_STATUSES, sort: "oldest" },
        { label: "Preparing", statuses: PREPARING_STATUSES, sort: "newest" },
        { label: "Ready", statuses: READY_STATUSES, sort: "newest" },
      ]}
      emptyTitle="No active orders"
      emptyDescription="Your new orders will appear here."
    />
  );
}
