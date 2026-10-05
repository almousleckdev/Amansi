import { TransactionsPage } from "@/components/analytics/transactions-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <TransactionsPage />
    </RequirePermission>
  );
}
