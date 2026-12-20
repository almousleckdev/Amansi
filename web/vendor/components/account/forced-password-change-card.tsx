"use client";

import Image from "next/image";
import { useRouter } from "next/navigation";
import { KeyRound } from "lucide-react";
import { ChangePasswordForm } from "@/components/account/change-password-form";
import { DEFAULT_AUTHENTICATED_PATH } from "@/lib/auth/constants";

export function ForcedPasswordChangeCard() {
  const router = useRouter();

  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-8 px-4 py-12">
      <Image src="/logo/icon.png" alt="Naddina" width={319} height={319} className="size-12 object-contain" />

      <div className="w-full max-w-md rounded-xl border bg-card p-8">
        <KeyRound className="size-8 text-muted-foreground" />
        <h1 className="mt-4 text-xl font-semibold tracking-tight">Choose your own password</h1>
        <p className="mt-2 mb-6 text-sm text-muted-foreground">
          You signed in with a temporary password. Set a new password to continue to your dashboard.
        </p>
        <ChangePasswordForm
          onChanged={() => {
            router.push(DEFAULT_AUTHENTICATED_PATH);
            router.refresh();
          }}
        />
      </div>
    </div>
  );
}
