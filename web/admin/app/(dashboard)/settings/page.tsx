import { AppearanceSettings } from "@/components/account/appearance-settings";
import { ChangePasswordForm } from "@/components/account/change-password-form";

export default function Page() {
  return (
    <div className="flex flex-col gap-8">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Settings</h1>
        <p className="text-sm text-muted-foreground">Preferences for your own account. Platform configuration lives under the Settings menu.</p>
      </div>
      <section className="flex flex-col gap-4">
        <h2 className="text-sm font-semibold">Appearance</h2>
        <AppearanceSettings />
      </section>
      <section className="flex flex-col gap-4">
        <h2 className="text-sm font-semibold">Security</h2>
        <ChangePasswordForm />
      </section>
    </div>
  );
}
