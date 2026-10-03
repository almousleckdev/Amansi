import Image from "next/image";
import { Suspense } from "react";
import type { Metadata } from "next";
import { LoginForm } from "@/components/forms/login-form";

export const metadata: Metadata = {
  title: "Sign in — Amansi Admin",
};

export default function LoginPage() {
  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-8 px-4 py-12">
      <div className="flex flex-col items-center gap-3">
        <Image src="/logo/icon.png" alt="Amansi" width={319} height={319} className="size-12 object-contain" priority />
        <span className="text-lg font-semibold tracking-tight">Amansi Admin</span>
      </div>

      <div className="w-full max-w-sm">
        <Suspense>
          <LoginForm />
        </Suspense>
      </div>

      <p className="max-w-sm text-center text-sm text-muted-foreground">
        Restricted to Amansi platform administrators.
      </p>
    </div>
  );
}
