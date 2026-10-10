import { RequirePermission } from "@/components/navigation/require-permission";
import { SupportInbox } from "@/components/chat/support-inbox";

export default function Page() {
  return (
    <RequirePermission permission="SUPPORT_READ">
      <SupportInbox />
    </RequirePermission>
  );
}
