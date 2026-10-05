import { CustomersPage } from "@/components/analytics/customers-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <CustomersPage />
    </RequirePermission>
  );
}
