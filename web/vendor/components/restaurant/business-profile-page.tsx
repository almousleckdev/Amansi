"use client";

import { useRef } from "react";
import { useRouter } from "next/navigation";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";
import { ImagePlus, Loader2 } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { ErrorState } from "@/components/feedback/error-state";
import { PhoneNumberField } from "@/components/forms/phone-number-field";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { BUSINESS_PROFILE_KEY, fetchBusinessProfile } from "@/lib/restaurant/queries";
import type { BusinessProfile } from "@/lib/restaurant/types";
import { BUSINESS_TYPE_LABELS } from "@/lib/validation/registration-schema";
import { businessProfileSchema, type BusinessProfileFormValues } from "@/lib/validation/restaurant-schemas";
import { ApiError } from "@/types/api";

const LOGO_TYPES = "image/jpeg,image/png,image/webp";
const MAX_LOGO_BYTES = 10 * 1024 * 1024;

const STATUS_LABELS: Record<string, string> = {
  PENDING_REVIEW: "Pending review",
  REJECTED: "Rejected",
  ACTIVE: "Active",
  SUSPENDED: "Suspended",
  DEACTIVATED: "Deactivated",
  DELETED: "Deleted",
};

function ReadOnlyRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex items-start justify-between gap-4 border-b py-2 text-sm last:border-b-0">
      <span className="text-muted-foreground">{label}</span>
      <span className="text-right font-medium">{value}</span>
    </div>
  );
}

function LogoUploader({ profile, canEdit }: { profile: BusinessProfile; canEdit: boolean }) {
  const queryClient = useQueryClient();
  const router = useRouter();
  const inputRef = useRef<HTMLInputElement>(null);

  const mutation = useMutation({
    mutationFn: async (file: File) => {
      const formData = new FormData();
      formData.append("logo", file);
      const response = await fetch("/api/restaurant/business/logo", { method: "POST", body: formData });
      if (!response.ok) {
        const problem = await response.json().catch(() => null);
        throw new ApiError(problem ?? { status: response.status, detail: "The logo could not be uploaded." });
      }
    },
    onSuccess: async () => {
      toast.success("Logo updated.");
      await queryClient.invalidateQueries({ queryKey: BUSINESS_PROFILE_KEY });
      router.refresh();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the logo."),
  });

  function handleFile(file: File | undefined) {
    if (!file) return;
    if (!LOGO_TYPES.split(",").includes(file.type)) {
      toast.error("The logo must be a JPG, PNG or WebP image.");
      return;
    }
    if (file.size > MAX_LOGO_BYTES) {
      toast.error("The logo must be 10MB or smaller.");
      return;
    }
    mutation.mutate(file);
    if (inputRef.current) inputRef.current.value = "";
  }

  return (
    <div className="flex items-center gap-4">
      {profile.logoUrl ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={profile.logoUrl} alt={`${profile.displayName} logo`} className="size-20 rounded-lg border bg-background object-contain" />
      ) : (
        <span className="flex size-20 items-center justify-center rounded-lg bg-primary text-2xl font-semibold text-primary-foreground">
          {profile.displayName.slice(0, 1).toUpperCase()}
        </span>
      )}
      {canEdit ? (
        <div className="flex flex-col gap-1">
          <input
            ref={inputRef}
            type="file"
            accept={LOGO_TYPES}
            className="sr-only"
            aria-label="Upload logo"
            onChange={(event) => handleFile(event.target.files?.[0])}
          />
          <Button type="button" variant="outline" size="sm" disabled={mutation.isPending} onClick={() => inputRef.current?.click()}>
            {mutation.isPending ? <Loader2 className="animate-spin" /> : <ImagePlus className="size-4" />}
            {profile.logoUrl ? "Replace logo" : "Upload logo"}
          </Button>
          <p className="text-xs text-muted-foreground">JPG, PNG or WebP · up to 10MB</p>
        </div>
      ) : null}
    </div>
  );
}

function ProfileForm({ profile, canEdit }: { profile: BusinessProfile; canEdit: boolean }) {
  const queryClient = useQueryClient();
  const router = useRouter();
  const {
    register,
    control,
    handleSubmit,
    formState: { errors, isDirty },
  } = useForm<BusinessProfileFormValues>({
    resolver: zodResolver(businessProfileSchema),
    defaultValues: {
      displayName: profile.displayName,
      description: profile.description ?? "",
      businessPhoneNumber: profile.businessPhoneNumber,
      businessEmail: profile.businessEmail,
    },
  });

  const mutation = useMutation({
    mutationFn: (values: BusinessProfileFormValues) =>
      clientFetch("/api/restaurant/business", { method: "PUT", body: { ...values, description: values.description || null } }),
    onSuccess: async () => {
      toast.success("Profile updated.");
      await queryClient.invalidateQueries({ queryKey: BUSINESS_PROFILE_KEY });
      router.refresh();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the profile."),
  });

  return (
    <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="profile-display-name">Display name</Label>
        <Input id="profile-display-name" className="h-11" disabled={!canEdit} {...register("displayName")} />
        {errors.displayName ? <p className="text-sm text-destructive">{errors.displayName.message}</p> : null}
      </div>

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="profile-description">Description</Label>
        <Textarea
          id="profile-description"
          rows={4}
          disabled={!canEdit}
          placeholder="Tell customers about your restaurant."
          {...register("description")}
        />
        {errors.description ? <p className="text-sm text-destructive">{errors.description.message}</p> : null}
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="profile-phone">Business phone</Label>
          <Controller
            control={control}
            name="businessPhoneNumber"
            render={({ field }) => (
              <PhoneNumberField
                id="profile-phone"
                value={field.value}
                onChange={field.onChange}
                onBlur={field.onBlur}
                disabled={!canEdit}
                ariaInvalid={Boolean(errors.businessPhoneNumber)}
              />
            )}
          />
          {errors.businessPhoneNumber ? <p className="text-sm text-destructive">{errors.businessPhoneNumber.message}</p> : null}
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="profile-email">Business email</Label>
          <Input id="profile-email" type="email" className="h-11" disabled={!canEdit} {...register("businessEmail")} />
          {errors.businessEmail ? <p className="text-sm text-destructive">{errors.businessEmail.message}</p> : null}
        </div>
      </div>

      {canEdit ? (
        <Button type="submit" className="self-start" disabled={!isDirty || mutation.isPending}>
          {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
          Save changes
        </Button>
      ) : null}
    </form>
  );
}

export function BusinessProfilePage() {
  const { can } = useAuth();
  const canEdit = can("PROFILE_UPDATE");
  const profile = useQuery({ queryKey: BUSINESS_PROFILE_KEY, queryFn: fetchBusinessProfile });

  return (
    <div className="flex flex-1 flex-col gap-6">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Business profile</h1>
        <p className="text-sm text-muted-foreground">How your restaurant appears to customers on Amansi.</p>
      </div>

      {profile.isLoading ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-24 w-full" />
          <Skeleton className="h-64 w-full" />
        </div>
      ) : null}

      {profile.isError ? (
        <ErrorState
          message={profile.error instanceof ApiError ? profile.error.message : undefined}
          onRetry={() => void profile.refetch()}
        />
      ) : null}

      {profile.data ? (
        <div className="grid gap-6 lg:grid-cols-[1fr_20rem]">
          <section className="flex flex-col gap-6 rounded-lg border p-4">
            <LogoUploader profile={profile.data} canEdit={canEdit} />
            <ProfileForm key={profile.data.displayName + (profile.data.description ?? "")} profile={profile.data} canEdit={canEdit} />
            {!canEdit ? <p className="text-sm text-muted-foreground">Only owners and managers can edit the profile.</p> : null}
          </section>

          <aside className="h-fit rounded-lg border p-4">
            <h2 className="mb-2 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Registration details</h2>
            <ReadOnlyRow label="Legal name" value={profile.data.legalName} />
            <ReadOnlyRow
              label="Business type"
              value={BUSINESS_TYPE_LABELS[profile.data.businessType as keyof typeof BUSINESS_TYPE_LABELS] ?? profile.data.businessType}
            />
            <div className="flex items-center justify-between gap-4 py-2 text-sm">
              <span className="text-muted-foreground">Status</span>
              <Badge variant={profile.data.status === "ACTIVE" ? "default" : "secondary"}>
                {STATUS_LABELS[profile.data.status] ?? profile.data.status}
              </Badge>
            </div>
            <p className="mt-2 text-xs text-muted-foreground">
              Legal details are verified by Amansi. Contact support to change them.
            </p>
          </aside>
        </div>
      ) : null}
    </div>
  );
}
