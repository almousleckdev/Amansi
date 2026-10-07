import { RequirePermission } from "@/components/navigation/require-permission";
import { PaymentConfigurationPage } from "@/components/settings/payment-configuration-page";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <PaymentConfigurationPage />
    </RequirePermission>
  );
}
