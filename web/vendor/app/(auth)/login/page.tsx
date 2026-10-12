import Image from "next/image";
import { Suspense } from "react";
import { LoginForm } from "@/components/forms/login-form";

export default function LoginPage() {
  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-8 px-4 py-12">
      <div className="flex flex-col items-center gap-3">
        <Image src="/logo/icon.png" alt="Naddina" width={319} height={319} className="size-12 object-contain" />
        <span className="text-lg font-semibold tracking-tight">Naddina Vendor</span>
      </div>

      <div className="w-full max-w-sm">
        <Suspense>
          <LoginForm />
        </Suspense>
      </div>

      <p className="max-w-sm text-center text-sm text-muted-foreground">
        New to Naddina?{" "}
        <span className="text-foreground">Sign in with your phone number and complete business registration.</span>
      </p>
    </div>
  );
}
