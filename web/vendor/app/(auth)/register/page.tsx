import { redirect } from "next/navigation";
import Image from "next/image";
import { getOnboardingToken } from "@/lib/auth/session";
import { LOGIN_PATH } from "@/lib/auth/constants";
import { RegistrationForm } from "@/components/forms/registration-form";

export default async function RegisterPage() {
  const onboardingToken = await getOnboardingToken();
  if (!onboardingToken) {
    redirect(LOGIN_PATH);
  }

  return (
    <div className="mx-auto flex min-h-svh max-w-3xl flex-col gap-8 px-4 py-12">
      <div className="flex flex-col items-center gap-3 text-center">
        <Image src="/logo/icon.png" alt="Naddina" width={319} height={319} className="size-12 object-contain" />
        <div className="space-y-1">
          <h1 className="text-2xl font-semibold tracking-tight">Register your business</h1>
          <p className="text-sm text-muted-foreground">
            Tell us about your business so we can review and approve your account.
          </p>
        </div>
      </div>

      <div className="rounded-xl border bg-card p-8">
        <RegistrationForm />
      </div>
    </div>
  );
}
