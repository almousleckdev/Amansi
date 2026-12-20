"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { Eye, EyeOff, Loader2, Lock, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { PhoneNumberField } from "@/components/forms/phone-number-field";
import { clientFetch } from "@/lib/api/client";
import { REGISTER_PATH, DEFAULT_AUTHENTICATED_PATH } from "@/lib/auth/constants";
import { otpVerifySchema, passwordLoginSchema, phoneRequestSchema } from "@/lib/validation/auth-schema";
import { type OtpVerifyValues } from "@/lib/validation/otp-verify-values";
import { type PasswordLoginValues } from "@/lib/validation/password-login-values";
import { type PhoneRequestValues } from "@/lib/validation/phone-request-values";
import { ApiError } from "@/types/api-error";

type Mode = "otp" | "password";
type OtpStep = "phone" | "code";
type AuthenticationOutcome = { linkedToBusiness: boolean };

function errorMessage(error: unknown): string {
  if (error instanceof ApiError) {
    return error.message || "Something went wrong. Please try again.";
  }
  return "Something went wrong. Please try again.";
}

function afterAuthentication(router: ReturnType<typeof useRouter>, outcome: AuthenticationOutcome) {
  router.push(outcome.linkedToBusiness ? DEFAULT_AUTHENTICATED_PATH : REGISTER_PATH);
  router.refresh();
}

function OtpLoginForm({ router }: { router: ReturnType<typeof useRouter> }) {
  const [step, setStep] = useState<OtpStep>("phone");
  const [phoneNumber, setPhoneNumber] = useState("");
  const [formError, setFormError] = useState<string | null>(null);

  const phoneForm = useForm<PhoneRequestValues>({ resolver: zodResolver(phoneRequestSchema) });
  const codeForm = useForm<OtpVerifyValues>({ resolver: zodResolver(otpVerifySchema) });

  async function requestCode(values: PhoneRequestValues) {
    setFormError(null);
    try {
      await clientFetch("/api/auth/otp/request", { method: "POST", body: values });
      setPhoneNumber(values.phoneNumber);
      codeForm.setValue("phoneNumber", values.phoneNumber);
      setStep("code");
    } catch (error) {
      setFormError(errorMessage(error));
    }
  }

  async function verifyCode(values: OtpVerifyValues) {
    setFormError(null);
    try {
      const outcome = await clientFetch<AuthenticationOutcome>("/api/auth/otp/verify", {
        method: "POST",
        body: values,
      });
      afterAuthentication(router, outcome);
    } catch (error) {
      setFormError(errorMessage(error));
    }
  }

  if (step === "phone") {
    return (
      <form onSubmit={phoneForm.handleSubmit(requestCode)} className="flex flex-col gap-5" noValidate>
        <div className="flex flex-col gap-2">
          <Label htmlFor="phoneNumber">Phone number</Label>
          <Controller
            control={phoneForm.control}
            name="phoneNumber"
            render={({ field }) => (
              <PhoneNumberField
                id="phoneNumber"
                autoFocus
                className="h-11 bg-muted/40"
                value={field.value ?? ""}
                onChange={field.onChange}
                onBlur={field.onBlur}
                ariaInvalid={Boolean(phoneForm.formState.errors.phoneNumber)}
              />
            )}
          />
          {phoneForm.formState.errors.phoneNumber ? (
            <p className="text-sm text-destructive">{phoneForm.formState.errors.phoneNumber.message}</p>
          ) : null}
        </div>

        {formError ? (
          <div role="alert" className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
            {formError}
          </div>
        ) : null}

        <Button type="submit" disabled={phoneForm.formState.isSubmitting} className="h-11 w-full gap-2 text-base">
          {phoneForm.formState.isSubmitting ? <Loader2 className="animate-spin" /> : null}
          {phoneForm.formState.isSubmitting ? "Sending code…" : "Send verification code"}
        </Button>
      </form>
    );
  }

  return (
    <form onSubmit={codeForm.handleSubmit(verifyCode)} className="flex flex-col gap-5" noValidate>
      <input type="hidden" {...codeForm.register("phoneNumber")} />
      <div className="flex flex-col gap-2">
        <div className="flex items-center justify-between">
          <Label htmlFor="code">Verification code</Label>
          <button
            type="button"
            onClick={() => setStep("phone")}
            className="text-sm text-muted-foreground hover:text-foreground"
          >
            Change number
          </button>
        </div>
        <p className="text-sm text-muted-foreground">Sent to {phoneNumber}</p>
        <div className="relative">
          <ShieldCheck className="pointer-events-none absolute top-1/2 left-3 size-4.5 -translate-y-1/2 text-muted-foreground" />
          <Input
            id="code"
            inputMode="numeric"
            autoFocus
            maxLength={4}
            placeholder="0000"
            aria-invalid={Boolean(codeForm.formState.errors.code)}
            className="h-11 bg-muted/40 pl-10 text-base tracking-widest"
            {...codeForm.register("code")}
          />
        </div>
        {codeForm.formState.errors.code ? (
          <p className="text-sm text-destructive">{codeForm.formState.errors.code.message}</p>
        ) : null}
      </div>

      {formError ? (
        <div role="alert" className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
          {formError}
        </div>
      ) : null}

      <Button type="submit" disabled={codeForm.formState.isSubmitting} className="h-11 w-full gap-2 text-base">
        {codeForm.formState.isSubmitting ? <Loader2 className="animate-spin" /> : null}
        {codeForm.formState.isSubmitting ? "Verifying…" : "Verify & continue"}
      </Button>
    </form>
  );
}

function PasswordLoginForm({ router }: { router: ReturnType<typeof useRouter> }) {
  const [showPassword, setShowPassword] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);

  const {
    register,
    control,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<PasswordLoginValues>({ resolver: zodResolver(passwordLoginSchema) });

  async function onSubmit(values: PasswordLoginValues) {
    setFormError(null);
    try {
      const outcome = await clientFetch<AuthenticationOutcome>("/api/auth/password/login", {
        method: "POST",
        body: values,
      });
      afterAuthentication(router, outcome);
    } catch (error) {
      setFormError(errorMessage(error));
    }
  }

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="flex flex-col gap-5" noValidate>
      <div className="flex flex-col gap-2">
        <Label htmlFor="phoneNumber">Phone number</Label>
        <Controller
          control={control}
          name="phoneNumber"
          render={({ field }) => (
            <PhoneNumberField
              id="phoneNumber"
              autoFocus
              className="h-11 bg-muted/40"
              value={field.value ?? ""}
              onChange={field.onChange}
              onBlur={field.onBlur}
              ariaInvalid={Boolean(errors.phoneNumber)}
            />
          )}
        />
        {errors.phoneNumber ? <p className="text-sm text-destructive">{errors.phoneNumber.message}</p> : null}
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
            className="h-11 bg-muted/40 px-10 text-base"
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
        {isSubmitting ? "Logging in…" : "Log in"}
      </Button>
    </form>
  );
}

export function LoginForm() {
  const router = useRouter();
  const [mode, setMode] = useState<Mode>("otp");

  return (
    <div className="rounded-xl border bg-card p-8">
      <div className="space-y-1">
        <h2 className="text-2xl font-semibold tracking-tight">Vendor sign in</h2>
        <p className="text-sm text-muted-foreground">Access your Naddina vendor dashboard.</p>
      </div>

      <div className="mt-6 grid grid-cols-2 gap-1 rounded-lg bg-muted p-1 text-sm font-medium">
        <button
          type="button"
          onClick={() => setMode("otp")}
          className={`rounded-md py-2 transition-colors ${mode === "otp" ? "bg-background shadow-sm" : "text-muted-foreground"}`}
        >
          Phone code
        </button>
        <button
          type="button"
          onClick={() => setMode("password")}
          className={`rounded-md py-2 transition-colors ${mode === "password" ? "bg-background shadow-sm" : "text-muted-foreground"}`}
        >
          Password
        </button>
      </div>

      <div className="mt-6">
        {mode === "otp" ? <OtpLoginForm router={router} /> : <PasswordLoginForm router={router} />}
      </div>
    </div>
  );
}
