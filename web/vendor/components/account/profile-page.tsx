"use client";

import { useAuth } from "@/components/providers/auth-provider";
import { ChangePasswordForm } from "@/components/account/change-password-form";
import { DeleteAccountSection } from "@/components/account/delete-account-section";
import { ROLE_LABELS } from "@/components/restaurant/staff-invite-dialog";
import { Badge } from "@/components/ui/badge";

function ProfileRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex items-start justify-between gap-4 border-b py-2 text-sm last:border-b-0">
      <span className="text-muted-foreground">{label}</span>
      <span className="text-right font-medium">{value}</span>
    </div>
  );
}

export function ProfilePage() {
  const { profile } = useAuth();

  return (
    <div className="flex max-w-2xl flex-1 flex-col gap-6">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Profile</h1>
        <p className="text-sm text-muted-foreground">Your account on {profile.businessDisplayName}.</p>
      </div>

      <section className="rounded-lg border p-4">
        <div className="mb-2 flex items-center justify-between">
          <h2 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">Account</h2>
          <Badge variant="secondary">{ROLE_LABELS[profile.role]}</Badge>
        </div>
        <ProfileRow label="Phone number" value={profile.phoneNumber} />
        <ProfileRow label="Role" value={ROLE_LABELS[profile.role]} />
        <ProfileRow label="Business" value={profile.businessDisplayName} />
      </section>

      <section className="rounded-lg border p-4">
        <h2 className="mb-4 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Change password</h2>
        <ChangePasswordForm />
      </section>

      <DeleteAccountSection />
    </div>
  );
}
