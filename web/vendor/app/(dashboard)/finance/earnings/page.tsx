import { EarningsPage } from "@/components/analytics/earnings-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <EarningsPage />
    </RequirePermission>
  );
}
