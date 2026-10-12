"use client";

import { useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { Eye, EyeOff, IdCard, Loader2, Lock } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { clientFetch } from "@/lib/api/client";
import { DEFAULT_AUTHENTICATED_PATH } from "@/lib/auth/constants";
import { loginSchema, type LoginFormValues } from "@/lib/validation/login-schema";
import { ApiError } from "@/types/api-error";
import { toast } from "sonner";

const GENERIC_ERROR = "Something went wrong. Please try again.";

function messageForError(error: ApiError): string {
  switch (error.code) {
    case "INVALID_CREDENTIALS":
      return "Incorrect username or password.";
    case "ACCOUNT_LOCKED":
      return "This account has been locked after repeated failed attempts. Contact another administrator for help.";
    default:
      return GENERIC_ERROR;
  }
}

export function LoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const [showPassword, setShowPassword] = useState(false);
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
      setFormError(error instanceof ApiError ? messageForError(error) : GENERIC_ERROR);
    }
  }

  return (
    <div className="rounded-xl border bg-card p-8">
      <div className="space-y-1">
        <h2 className="text-2xl font-semibold tracking-tight">Admin sign in</h2>
        <p className="text-sm text-muted-foreground">Access the Naddina platform admin panel.</p>
      </div>

      <form onSubmit={handleSubmit(onSubmit)} className="mt-6 flex flex-col gap-5" noValidate>
        <div className="flex flex-col gap-2">
          <Label htmlFor="username">Username</Label>
          <div className="relative">
            <IdCard className="pointer-events-none absolute top-1/2 left-3 size-4.5 -translate-y-1/2 text-muted-foreground" />
            <Input
              id="username"
              autoComplete="username"
              autoFocus
              aria-invalid={Boolean(errors.username)}
              className="h-11 bg-muted/40 pl-10 text-base md:text-base"
              {...register("username")}
            />
          </div>
          {errors.username ? <p className="text-sm text-destructive">{errors.username.message}</p> : null}
        </div>

        <div className="flex flex-col gap-2">
          <Label htmlFor="password">Password</Label>
          <div className="relative">
            <Lock className="pointer-events-none absolute top-1/2 left-3 size-4.5 -translate-y-1/2 text-muted-foreground" />
            <Input
              id="password"
              type={showPassword ? "text" : "password"}
              autoComplete="current-password"
              aria-invalid={Boolean(errors.password)}
              className="h-11 bg-muted/40 px-10 text-base md:text-base"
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

        {formError ? (
          <div role="alert" className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
            {formError}
          </div>
        ) : null}

        <Button type="submit" disabled={isSubmitting} className="h-11 w-full gap-2 text-base">
          {isSubmitting ? <Loader2 className="animate-spin" /> : null}
          {isSubmitting ? "Signing in…" : "Sign in"}
        </Button>
      </form>
    </div>
  );
}
