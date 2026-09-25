import { redirect } from "next/navigation";
import { loadVendorProfile } from "@/lib/auth/load-profile";
import { DEFAULT_AUTHENTICATED_PATH, REJECTED_PATH, WAITING_PATH } from "@/lib/auth/constants";
import { AuthProvider } from "@/components/providers/auth-provider";
import { SuspendedAccountCard } from "@/components/feedback/suspended-account-card";

export default async function SuspendedPage() {
  const profile = await loadVendorProfile();

  if (profile.businessStatus === "ACTIVE") {
    redirect(DEFAULT_AUTHENTICATED_PATH);
  }
  if (profile.businessStatus === "REJECTED") {
    redirect(REJECTED_PATH);
  }
  if (profile.businessStatus === "PENDING_REVIEW") {
    redirect(WAITING_PATH);
  }

  return (
    <AuthProvider profile={profile}>
      <SuspendedAccountCard
        businessDisplayName={profile.businessDisplayName}
        status={profile.businessStatus}
        reason={profile.businessStatusReason}
      />
    </AuthProvider>
  );
}
