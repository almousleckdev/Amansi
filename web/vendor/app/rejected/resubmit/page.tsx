import { redirect } from "next/navigation";
import Image from "next/image";
import { loadVendorProfile } from "@/lib/auth/load-profile";
import { DEFAULT_AUTHENTICATED_PATH, SUSPENDED_PATH, WAITING_PATH } from "@/lib/auth/constants";
import { ResubmitApplicationPage } from "@/components/forms/resubmit-application-page";

export default async function ResubmitPage() {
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
  if (!profile.businessCanResubmit) {
    redirect("/rejected");
  }

  return (
    <div className="mx-auto flex min-h-svh max-w-3xl flex-col gap-8 px-4 py-12">
      <div className="flex flex-col items-center gap-3 text-center">
        <Image src="/logo/icon.png" alt="Naddina" width={319} height={319} className="size-12 object-contain" />
        <div className="space-y-1">
          <h1 className="text-2xl font-semibold tracking-tight">Fix your application</h1>
          <p className="text-sm text-muted-foreground">
            Update the details for {profile.businessDisplayName} and send it back for review.
          </p>
        </div>
      </div>

      <div className="rounded-xl border bg-card p-8">
        <ResubmitApplicationPage />
      </div>
    </div>
  );
}
