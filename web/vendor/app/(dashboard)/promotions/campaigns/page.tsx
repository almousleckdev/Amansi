import { RequirePermission } from "@/components/navigation/require-permission";
import { CampaignsPage } from "@/components/promotions/campaigns-page";

export default function Page() {
  return (
    <RequirePermission permission="PROMOTION_READ">
      <CampaignsPage />
    </RequirePermission>
  );
}
