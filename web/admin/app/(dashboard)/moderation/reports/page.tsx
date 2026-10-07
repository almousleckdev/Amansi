import { ModerationReportsPage } from "@/components/moderation/moderation-reports-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="REVIEW_READ">
      <ModerationReportsPage />
    </RequirePermission>
  );
}
