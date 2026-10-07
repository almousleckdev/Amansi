import { ReviewModerationPage } from "@/components/moderation/review-moderation-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="REVIEW_READ">
      <ReviewModerationPage />
    </RequirePermission>
  );
}
