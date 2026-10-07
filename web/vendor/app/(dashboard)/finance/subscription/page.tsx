import { SubscriptionPage } from "@/components/subscription/subscription-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <SubscriptionPage />
    </RequirePermission>
  );
}
