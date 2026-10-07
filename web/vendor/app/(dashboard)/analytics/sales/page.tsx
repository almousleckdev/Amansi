import { SalesPage } from "@/components/analytics/sales-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <SalesPage />
    </RequirePermission>
  );
}
