import { SupportPage } from "@/components/support/support-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="SUPPORT_READ">
      <SupportPage />
    </RequirePermission>
  );
}
