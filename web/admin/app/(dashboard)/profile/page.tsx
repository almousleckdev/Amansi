import { ChangePasswordForm } from "@/components/account/change-password-form";
import { ProfileForm } from "@/components/account/profile-form";

export default function Page() {
  return (
    <div className="flex flex-col gap-8">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">My profile</h1>
        <p className="text-sm text-muted-foreground">Your personal details and sign-in security.</p>
      </div>
      <ProfileForm />
      <section className="flex flex-col gap-4">
        <h2 className="text-sm font-semibold">Change password</h2>
        <ChangePasswordForm />
      </section>
    </div>
  );
}
