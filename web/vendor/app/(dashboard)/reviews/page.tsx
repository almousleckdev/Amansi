import { ReviewsPage } from "@/components/reviews/reviews-page";
import { RequirePermission } from "@/components/navigation/require-permission";

export default function Page() {
  return (
    <RequirePermission permission="REVIEW_READ">
      <ReviewsPage />
    </RequirePermission>
  );
}
