import { Suspense } from "react";
import Image from "next/image";
import type { Metadata } from "next";
import { ShieldCheck } from "lucide-react";
import { LoginForm } from "@/components/forms/login-form";

export const metadata: Metadata = {
  title: "Sign in — Amansi Admin",
};

export default function LoginPage() {
  return (
    <div className="grid min-h-svh lg:grid-cols-2">
      <div className="relative hidden flex-col justify-between bg-neutral-950 p-10 text-neutral-50 lg:flex">
        <div className="flex items-center gap-2">
          <Image src="/logo/logo.png" alt="Amansi" width={32} height={32} className="rounded-sm" />
          <span className="text-sm font-semibold tracking-wide">AMANSI</span>
        </div>
        <div className="space-y-3">
          <h1 className="text-2xl font-semibold tracking-tight">Platform Admin</h1>
          <p className="max-w-sm text-sm text-neutral-400">
            Internal control center for vendor, driver, and platform operations across the Amansi
            marketplace.
          </p>
        </div>
        <div className="flex items-start gap-2 text-xs text-neutral-500">
          <ShieldCheck className="mt-0.5 size-4 shrink-0" />
          <p>Restricted to authorized platform administrators. All access is logged and audited.</p>
        </div>
      </div>

      <div className="flex flex-col items-center justify-center gap-8 p-6">
        <div className="flex w-full max-w-sm flex-col gap-8">
          <div className="flex flex-col items-center gap-2 text-center lg:hidden">
            <Image src="/logo/logo.png" alt="Amansi" width={40} height={40} className="rounded-sm" />
            <span className="text-sm font-semibold tracking-wide">AMANSI ADMIN</span>
          </div>
          <div className="space-y-1">
            <h2 className="text-lg font-semibold tracking-tight">Sign in</h2>
            <p className="text-sm text-muted-foreground">Enter your administrator credentials to continue.</p>
          </div>
          <Suspense>
            <LoginForm />
          </Suspense>
        </div>
      </div>
    </div>
  );
}
