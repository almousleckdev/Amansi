"use client";

import { useRef } from "react";
import { ImagePlus, Loader2, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";

export const IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"];
export const MAX_IMAGE_BYTES = 10 * 1024 * 1024;

type Variant = "logo" | "cover";

type BusinessImageUploaderProps = {
  label: string;
  variant: Variant;
  imageUrl: string | null;
  placeholder: React.ReactNode;
  canEdit: boolean;
  pending: boolean;
  onUpload: (file: File) => void;
  onInvalid: (message: string) => void;
  onRemove?: () => void;
};

const PREVIEW_CLASS: Record<Variant, string> = {
  logo: "size-20 rounded-lg border bg-background object-contain",
  cover: "aspect-[16/7] w-full rounded-lg border bg-muted object-cover",
};

export function BusinessImageUploader({
  label,
  variant,
  imageUrl,
  placeholder,
  canEdit,
  pending,
  onUpload,
  onInvalid,
  onRemove,
}: BusinessImageUploaderProps) {
  const inputRef = useRef<HTMLInputElement>(null);

  function handleFile(file: File | undefined) {
    if (!file) return;
    if (!IMAGE_TYPES.includes(file.type)) {
      onInvalid(`The ${label} must be a JPG, PNG or WebP image.`);
    } else if (file.size > MAX_IMAGE_BYTES) {
      onInvalid(`The ${label} must be 10MB or smaller.`);
    } else {
      onUpload(file);
    }
    if (inputRef.current) inputRef.current.value = "";
  }

  const layout = variant === "logo" ? "flex items-center gap-4" : "flex flex-col gap-3";

  return (
    <div className={layout}>
      {imageUrl ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={imageUrl} alt={label} className={PREVIEW_CLASS[variant]} />
      ) : (
        placeholder
      )}
      {canEdit ? (
        <div className="flex flex-col gap-1">
          <input
            ref={inputRef}
            type="file"
            accept={IMAGE_TYPES.join(",")}
            className="sr-only"
            aria-label={`Upload ${label}`}
            onChange={(event) => handleFile(event.target.files?.[0])}
          />
          <div className="flex flex-wrap gap-2">
            <Button type="button" variant="outline" size="sm" disabled={pending} onClick={() => inputRef.current?.click()}>
              {pending ? <Loader2 className="animate-spin" /> : <ImagePlus className="size-4" />}
              {imageUrl ? `Replace ${label}` : `Upload ${label}`}
            </Button>
            {imageUrl && onRemove ? (
              <Button type="button" variant="outline" size="sm" disabled={pending} onClick={onRemove}>
                <Trash2 className="size-4" />
                Remove {label}
              </Button>
            ) : null}
          </div>
          <p className="text-xs text-muted-foreground">JPG, PNG or WebP · up to 10MB</p>
        </div>
      ) : null}
    </div>
  );
}
