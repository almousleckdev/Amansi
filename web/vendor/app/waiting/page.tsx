import { redirect } from "next/navigation";
import { loadVendorProfile } from "@/lib/auth/load-profile";
import { DEFAULT_AUTHENTICATED_PATH, REJECTED_PATH, SUSPENDED_PATH } from "@/lib/auth/constants";
import { AuthProvider } from "@/components/providers/auth-provider";
import { WaitingReviewCard } from "@/components/feedback/waiting-review-card";

export default async function WaitingPage() {
  const profile = await loadVendorProfile();

  if (profile.businessStatus === "ACTIVE") {
    redirect(DEFAULT_AUTHENTICATED_PATH);
  }
  if (profile.businessStatus === "REJECTED") {
    redirect(REJECTED_PATH);
  }
  if (profile.businessStatus === "SUSPENDED" || profile.businessStatus === "DEACTIVATED" || profile.businessStatus === "DELETED") {
    redirect(SUSPENDED_PATH);
  }

  return (
    <AuthProvider profile={profile}>
      <WaitingReviewCard businessDisplayName={profile.businessDisplayName} />
    </AuthProvider>
  );
}
