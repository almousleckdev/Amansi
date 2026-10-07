import { DeliveryListPage } from "@/components/deliveries/delivery-list-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="DELIVERY_READ">
      <DeliveryListPage />
    </RequirePermission>
  );
}
