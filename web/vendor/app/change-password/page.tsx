import { redirect } from "next/navigation";
import { loadVendorProfile } from "@/lib/auth/load-profile";
import { DEFAULT_AUTHENTICATED_PATH } from "@/lib/auth/constants";
import { AuthProvider } from "@/components/providers/auth-provider";
import { ForcedPasswordChangeCard } from "@/components/account/forced-password-change-card";

export default async function ChangePasswordPage() {
  const profile = await loadVendorProfile();

  if (!profile.mustChangePassword) {
    redirect(DEFAULT_AUTHENTICATED_PATH);
  }

  return (
    <AuthProvider profile={profile}>
      <ForcedPasswordChangeCard />
    </AuthProvider>
  );
}
