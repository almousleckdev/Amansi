import { SubscriptionsPage } from "@/components/subscriptions/subscriptions-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="SUBSCRIPTION_READ">
      <SubscriptionsPage />
    </RequirePermission>
  );
}
