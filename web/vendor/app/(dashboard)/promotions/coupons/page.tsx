import { RequirePermission } from "@/components/navigation/require-permission";
import { CouponsPage } from "@/components/promotions/coupons-page";

export default function Page() {
  return (
    <RequirePermission permission="PROMOTION_READ">
      <CouponsPage />
    </RequirePermission>
  );
}
