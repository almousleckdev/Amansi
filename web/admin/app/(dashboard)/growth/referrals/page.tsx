import { RequirePermission } from "@/components/navigation/require-permission";
import { ReferralsPage } from "@/components/referrals/referrals-page";

export default function Page() {
  return (
    <RequirePermission permission="REFERRAL_READ">
      <ReferralsPage />
    </RequirePermission>
  );
}
