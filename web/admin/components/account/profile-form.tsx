"use client";

import { useRef } from "react";
import { useRouter } from "next/navigation";
import { useMutation } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { toast } from "sonner";
import { Camera, Loader2 } from "lucide-react";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { accountInitials, accountName } from "@/lib/account/presentation";
import { profileSchema } from "@/lib/validation/account-schemas";
import { type ProfileFormValues } from "@/lib/validation/profile-form-values";
import { ApiError } from "@/types/api-error";

const IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"];
const MAX_IMAGE_BYTES = 10 * 1024 * 1024;

async function uploadAvatar(image: File) {
  const formData = new FormData();
  formData.append("image", image);
  const response = await fetch("/api/account/avatar", { method: "POST", body: formData });
  if (!response.ok) {
    const problem = await response.json().catch(() => null);
    throw new ApiError(problem ?? { status: response.status, detail: "The image could not be uploaded." });
  }
}

export function ProfileForm() {
  const router = useRouter();
  const { profile } = useAuth();
  const inputRef = useRef<HTMLInputElement>(null);

  const {
    register,
    handleSubmit,
    formState: { errors, isDirty },
  } = useForm<ProfileFormValues>({
    resolver: zodResolver(profileSchema),
    defaultValues: {
      displayName: profile.displayName ?? "",
      email: profile.email ?? "",
      phone: profile.phone ?? "",
    },
  });

  const save = useMutation({
    mutationFn: (values: ProfileFormValues) => clientFetch("/api/account/profile", { method: "PUT", body: values }),
    onSuccess: () => {
      toast.success("Profile updated.");
      router.refresh();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the profile."),
  });

  const avatar = useMutation({
    mutationFn: uploadAvatar,
    onSuccess: () => {
      toast.success("Profile image updated.");
      router.refresh();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not upload the image."),
  });

  function handleImage(file: File | undefined) {
    if (!file) return;
    if (!IMAGE_TYPES.includes(file.type)) {
      toast.error("The image must be a JPG, PNG or WebP file.");
      return;
    }
    if (file.size > MAX_IMAGE_BYTES) {
      toast.error("The image must be 10MB or smaller.");
      return;
    }
    avatar.mutate(file);
  }

  return (
    <div className="flex max-w-xl flex-col gap-6">
      <div className="flex items-center gap-4">
        <Avatar className="size-20">
          {profile.avatarUrl ? <AvatarImage src={profile.avatarUrl} alt={accountName(profile)} /> : null}
          <AvatarFallback className="text-xl">{accountInitials(profile)}</AvatarFallback>
        </Avatar>
        <div>
          <input
            ref={inputRef}
            type="file"
            accept={IMAGE_TYPES.join(",")}
            className="sr-only"
            aria-label="Upload profile image"
            onChange={(event) => {
              handleImage(event.target.files?.[0]);
              event.target.value = "";
            }}
          />
          <Button type="button" variant="outline" size="sm" disabled={avatar.isPending} onClick={() => inputRef.current?.click()}>
            {avatar.isPending ? <Loader2 className="animate-spin" /> : <Camera className="size-4" />}
            {profile.avatarUrl ? "Change image" : "Upload image"}
          </Button>
          <p className="mt-1 text-xs text-muted-foreground">JPG, PNG or WebP · up to 10MB</p>
        </div>
      </div>

      <form onSubmit={handleSubmit((values) => save.mutate(values))} className="flex flex-col gap-4">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="profile-username">Username</Label>
          <Input id="profile-username" className="h-11" value={profile.username} readOnly disabled />
        </div>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="profile-display-name">Display name</Label>
          <Input id="profile-display-name" className="h-11" placeholder="e.g. Aminata Traoré" {...register("displayName")} />
          {errors.displayName ? <p className="text-sm text-destructive">{errors.displayName.message}</p> : null}
        </div>

        <div className="grid gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="profile-email">Email</Label>
            <Input id="profile-email" type="email" className="h-11" {...register("email")} />
            {errors.email ? <p className="text-sm text-destructive">{errors.email.message}</p> : null}
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="profile-phone">Phone</Label>
            <Input id="profile-phone" className="h-11" placeholder="+22370123456" {...register("phone")} />
            {errors.phone ? <p className="text-sm text-destructive">{errors.phone.message}</p> : null}
          </div>
        </div>

        <Button type="submit" className="h-11 self-start" disabled={save.isPending || !isDirty}>
          {save.isPending ? <Loader2 className="animate-spin" /> : null}
          Save changes
        </Button>
      </form>
    </div>
  );
}
