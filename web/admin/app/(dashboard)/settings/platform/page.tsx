import { RequirePermission } from "@/components/navigation/require-permission";
import { PlatformRulesPage } from "@/components/settings/platform-rules-page";

export default function Page() {
  return (
    <RequirePermission permission="FINANCE_READ">
      <PlatformRulesPage />
    </RequirePermission>
  );
}
