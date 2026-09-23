"use client";

import { useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { Building2, Eye, EyeOff, IdCard, KeyRound, Lock, Loader2, Mail } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { clientFetch } from "@/lib/api/client";
import { DEFAULT_AUTHENTICATED_PATH } from "@/lib/auth/constants";
import { loginSchema, type LoginFormValues } from "@/lib/validation/login-schema";
import { ApiError } from "@/types/api";
import { toast } from "sonner";

function messageForError(error: ApiError): string {
  switch (error.code) {
    case "INVALID_CREDENTIALS":
      return "Incorrect username or password.";
    case "ACCOUNT_LOCKED":
      return "This account has been locked after repeated failed attempts. Contact another administrator for help.";
    default:
      return "Something went wrong. Please try again.";
  }
}

const fieldInputClass = "h-11 text-base md:text-base";

export function LoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [showPassword, setShowPassword] = useState(false);
  const [rememberSession, setRememberSession] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
  });

  async function onSubmit(values: LoginFormValues) {
    setFormError(null);
    try {
      const result = await clientFetch<{ mustChangePassword: boolean }>("/api/auth/login", {
        method: "POST",
        body: values,
      });

      if (result.mustChangePassword) {
        toast.info("You'll need to set a new password soon.");
      }

      const next = searchParams.get("next") ?? DEFAULT_AUTHENTICATED_PATH;
      router.push(next);
      router.refresh();
    } catch (error) {
      setFormError(error instanceof ApiError ? messageForError(error) : "Something went wrong. Please try again.");
    }
  }

  return (
    <div className="rounded-xl border bg-card p-8">
      <div className="flex items-start justify-between gap-4">
        <div className="space-y-1">
          <h2 className="text-2xl font-semibold tracking-tight">Operator Authentication</h2>
          <p className="text-sm text-muted-foreground">Verify identity to assume privileged command role.</p>
        </div>
        <span className="mt-1 flex shrink-0 items-center gap-1.5 text-xs font-medium text-muted-foreground">
          <Lock className="size-4" />
          Zero-Trust Enforced
        </span>
      </div>

      <form onSubmit={handleSubmit(onSubmit)} className="mt-8 flex flex-col gap-5" noValidate>
        <div className="flex flex-col gap-2">
          <Label htmlFor="username" className="text-sm font-medium">
            Corporate Email / Admin ID <span className="text-destructive">*</span>
          </Label>
          <div className="relative">
            <IdCard className="pointer-events-none absolute top-1/2 left-3 size-4.5 -translate-y-1/2 text-muted-foreground" />
            <Input
              id="username"
              autoComplete="username"
              autoFocus
              placeholder="k.mensah@amansi.com"
              aria-invalid={Boolean(errors.username)}
              className={`${fieldInputClass} bg-muted/40 pl-10`}
              {...register("username")}
            />
          </div>
          {errors.username ? <p className="text-sm text-destructive">{errors.username.message}</p> : null}
        </div>

        <div className="flex flex-col gap-2">
          <div className="flex items-center justify-between">
            <Label htmlFor="password" className="text-sm font-medium">
              Password <span className="text-destructive">*</span>
            </Label>
            <span className="cursor-not-allowed text-sm text-muted-foreground/70">Forgot password?</span>
          </div>
          <div className="relative">
            <Lock className="pointer-events-none absolute top-1/2 left-3 size-4.5 -translate-y-1/2 text-muted-foreground" />
            <Input
              id="password"
              type={showPassword ? "text" : "password"}
              autoComplete="current-password"
              aria-invalid={Boolean(errors.password)}
              className={`${fieldInputClass} bg-muted/40 px-10`}
              {...register("password")}
            />
            <button
              type="button"
              onClick={() => setShowPassword((value) => !value)}
              className="absolute top-1/2 right-3 -translate-y-1/2 text-muted-foreground hover:text-foreground"
              aria-label={showPassword ? "Hide password" : "Show password"}
            >
              {showPassword ? <EyeOff className="size-4.5" /> : <Eye className="size-4.5" />}
            </button>
          </div>
          {errors.password ? <p className="text-sm text-destructive">{errors.password.message}</p> : null}
        </div>

        <div className="flex items-start justify-between gap-3 rounded-lg border bg-muted/30 p-4">
          <div className="flex items-start gap-3">
            <KeyRound className="mt-0.5 size-5 shrink-0 text-muted-foreground" />
            <div>
              <p className="text-sm font-medium">Hardware Key / TOTP Requirement</p>
              <p className="text-sm text-muted-foreground">MFA enforced on all tier-1 administrative roles.</p>
            </div>
          </div>
          <span className="mt-0.5 shrink-0 text-xs font-medium text-muted-foreground">FIDO2 / U2F</span>
        </div>

        <label className="flex cursor-pointer items-center gap-2.5 text-sm text-muted-foreground select-none">
          <input
            type="checkbox"
            checked={rememberSession}
            onChange={(event) => setRememberSession(event.target.checked)}
            className="size-4 rounded border-input accent-primary"
          />
          Remember terminal session (12h)
        </label>

        {formError ? (
          <div role="alert" className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
            {formError}
          </div>
        ) : null}

        <Button type="submit" disabled={isSubmitting} className="h-11 w-full gap-2 text-base">
          {isSubmitting ? <Loader2 className="animate-spin" /> : <Lock className="size-4.5" />}
          {isSubmitting ? "Authenticating…" : "Authenticate & Request Session Token"}
        </Button>
      </form>

      <div className="my-6 flex items-center gap-3">
        <div className="h-px flex-1 bg-border" />
        <span className="text-xs font-medium tracking-wide text-muted-foreground uppercase">
          Or sign in via identity provider
        </span>
        <div className="h-px flex-1 bg-border" />
      </div>

      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
        <button
          type="button"
          disabled
          className="flex h-11 cursor-not-allowed items-center justify-center gap-2 rounded-lg border bg-background px-3 text-sm font-medium text-muted-foreground opacity-60"
        >
          <Building2 className="size-4.5" />
          Okta Enterprise SSO
        </button>
        <button
          type="button"
          disabled
          className="flex h-11 cursor-not-allowed items-center justify-center gap-2 rounded-lg border bg-background px-3 text-sm font-medium text-muted-foreground opacity-60"
        >
          <Mail className="size-4.5" />
          Google Workspace Admin
        </button>
      </div>

      <div className="mt-6 flex items-center justify-between border-t pt-4 text-xs text-muted-foreground">
        <span className="flex items-center gap-1.5">
          <span className="size-1.5 rounded-full bg-success" />
          Auth Broker: Online (Cluster GH-ACC-01)
        </span>
        <span>Latency: 28ms</span>
      </div>
    </div>
  );
}
