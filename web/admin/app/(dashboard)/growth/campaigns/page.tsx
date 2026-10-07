import { CampaignsPage } from "@/components/promotions/campaigns-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="PROMOTION_READ">
      <CampaignsPage />
    </RequirePermission>
  );
}
