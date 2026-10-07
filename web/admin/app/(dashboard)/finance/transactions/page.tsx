import { TransactionsPage } from "@/components/finance/transactions-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <TransactionsPage />
    </RequirePermission>
  );
}
