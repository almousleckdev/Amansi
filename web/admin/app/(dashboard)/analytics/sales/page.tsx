import { PlatformSalesPage } from "@/components/analytics/platform-sales-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="ANALYTICS_READ">
      <PlatformSalesPage />
    </RequirePermission>
  );
}
