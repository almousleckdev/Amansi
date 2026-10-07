import { RequirePermission } from "@/components/navigation/require-permission";
import { PromotionsPage } from "@/components/promotions/promotions-page";

export default function Page() {
  return (
    <RequirePermission permission="PROMOTION_READ">
      <PromotionsPage />
    </RequirePermission>
  );
}
