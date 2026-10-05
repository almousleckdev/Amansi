import { RefundsPage } from "@/components/finance/refunds-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <RefundsPage />
    </RequirePermission>
  );
}
