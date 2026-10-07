import { OverviewPage } from "@/components/analytics/overview-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="ANALYTICS_READ">
      <OverviewPage />
    </RequirePermission>
  );
}
