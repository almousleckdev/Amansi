import { PayoutsPage } from "@/components/analytics/payouts-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <PayoutsPage />
    </RequirePermission>
  );
}
