"use client";

import { useRouter } from "next/navigation";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { BusinessPreviewCard } from "@/components/restaurant/business-preview-card";
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { ErrorState } from "@/components/feedback/error-state";
import { PhoneNumberField } from "@/components/forms/phone-number-field";
import { BusinessImageUploader } from "@/components/restaurant/business-image-uploader";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { BUSINESS_PROFILE_KEY, fetchBusinessProfile } from "@/lib/restaurant/queries";
import type { BusinessProfile } from "@/lib/restaurant/business-profile";
import { BUSINESS_TYPE_LABELS } from "@/lib/validation/registration-schema";
import { businessProfileSchema } from "@/lib/validation/restaurant-schemas";
import { type BusinessProfileFormValues } from "@/lib/validation/business-profile-form-values";
import { ApiError } from "@/types/api-error";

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

function useBusinessImageMutations(endpoint: string, field: string, label: string) {
  const queryClient = useQueryClient();
  const router = useRouter();

  async function refresh() {
    await queryClient.invalidateQueries({ queryKey: BUSINESS_PROFILE_KEY });
    router.refresh();
  }

  const upload = useMutation({
    mutationFn: async (file: File) => {
      const formData = new FormData();
      formData.append(field, file);
      const response = await fetch(endpoint, { method: "POST", body: formData });
      if (!response.ok) {
        const problem = await response.json().catch(() => null);
        throw new ApiError(problem ?? { status: response.status, detail: `The ${label} could not be uploaded.` });
      }
    },
    onSuccess: async () => {
      toast.success(`${label.charAt(0).toUpperCase()}${label.slice(1)} updated.`);
      await refresh();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : `Could not update the ${label}.`),
  });

  const remove = useMutation({
    mutationFn: () => clientFetch(endpoint, { method: "DELETE" }),
    onSuccess: async () => {
      toast.success(`${label.charAt(0).toUpperCase()}${label.slice(1)} removed.`);
      await refresh();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : `Could not remove the ${label}.`),
  });

  return { upload, remove };
}

function LogoUploader({ profile, canEdit }: { profile: BusinessProfile; canEdit: boolean }) {
  const { upload } = useBusinessImageMutations("/api/restaurant/business/logo", "logo", "logo");
  return (
    <BusinessImageUploader
      label="logo"
      variant="logo"
      imageUrl={profile.logoUrl}
      placeholder={
        <span className="flex size-20 items-center justify-center rounded-lg bg-primary text-2xl font-semibold text-primary-foreground">
          {profile.displayName.slice(0, 1).toUpperCase()}
        </span>
      }
      canEdit={canEdit}
      pending={upload.isPending}
      onUpload={(file) => upload.mutate(file)}
      onInvalid={(message) => toast.error(message)}
    />
  );
}

function CoverImageUploader({ profile, canEdit }: { profile: BusinessProfile; canEdit: boolean }) {
  const { upload, remove } = useBusinessImageMutations("/api/restaurant/business/cover-image", "coverImage", "cover image");
  return (
    <BusinessImageUploader
      label="cover image"
      variant="cover"
      imageUrl={profile.coverImageUrl}
      placeholder={
        <span className="flex aspect-[16/7] w-full items-center justify-center rounded-lg border border-dashed bg-muted text-sm text-muted-foreground">
          Customers see this photo at the top of your restaurant page.
        </span>
      }
      canEdit={canEdit}
      pending={upload.isPending || remove.isPending}
      onUpload={(file) => upload.mutate(file)}
      onInvalid={(message) => toast.error(message)}
      onRemove={() => remove.mutate()}
    />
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
      <PageHeader title="Business profile" description="How your restaurant appears to customers on Naddina." />

      {profile.isLoading ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-24 w-full rounded-2xl" />
          <Skeleton className="h-64 w-full rounded-2xl" />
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
          <section className="flex flex-col gap-6 rounded-2xl border bg-card p-4">
            <CoverImageUploader profile={profile.data} canEdit={canEdit} />
            <LogoUploader profile={profile.data} canEdit={canEdit} />
            <ProfileForm key={profile.data.displayName + (profile.data.description ?? "")} profile={profile.data} canEdit={canEdit} />
            {!canEdit ? <p className="text-sm text-muted-foreground">Only owners and managers can edit the profile.</p> : null}
          </section>

          <aside className="flex h-fit flex-col gap-4">
            <BusinessPreviewCard profile={profile.data} />
            <div className="rounded-2xl border bg-card p-4">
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
              Legal details are verified by Naddina. Contact support to change them.
            </p>
            </div>
          </aside>
        </div>
      ) : null}
    </div>
  );
}
