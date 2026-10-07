import { redirect } from "next/navigation";
import { loadVendorProfile } from "@/lib/auth/load-profile";
import { DEFAULT_AUTHENTICATED_PATH, SUSPENDED_PATH, WAITING_PATH } from "@/lib/auth/constants";
import { AuthProvider } from "@/components/providers/auth-provider";
import { RejectedApplicationCard } from "@/components/feedback/rejected-application-card";

export default async function RejectedPage() {
  const profile = await loadVendorProfile();

  if (profile.businessStatus === "ACTIVE") {
    redirect(DEFAULT_AUTHENTICATED_PATH);
  }
  if (profile.businessStatus === "PENDING_REVIEW") {
    redirect(WAITING_PATH);
  }
  if (profile.businessStatus === "SUSPENDED" || profile.businessStatus === "DEACTIVATED" || profile.businessStatus === "DELETED") {
    redirect(SUSPENDED_PATH);
  }

  return (
    <AuthProvider profile={profile}>
      <RejectedApplicationCard
        businessDisplayName={profile.businessDisplayName}
        rejectionReason={profile.businessRejectionReason}
        canResubmit={profile.businessCanResubmit}
      />
    </AuthProvider>
  );
}
