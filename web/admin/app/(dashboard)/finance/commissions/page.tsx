import { CommissionsPage } from "@/components/finance/commissions-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <CommissionsPage />
    </RequirePermission>
  );
}
