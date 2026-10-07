import { LiveDeliveriesPage } from "@/components/deliveries/live-deliveries-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="DELIVERY_READ">
      <LiveDeliveriesPage />
    </RequirePermission>
  );
}
