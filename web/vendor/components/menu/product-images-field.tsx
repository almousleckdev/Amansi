"use client";

import { useEffect, useMemo, useRef } from "react";
import { ImagePlus, X } from "lucide-react";
import { Label } from "@/components/ui/label";
import { MAX_PRODUCT_IMAGES } from "@/lib/menu/types";
import { type ProductImage } from "@/lib/menu/product-image";

const IMAGE_TYPES = "image/jpeg,image/png,image/webp";
const MAX_IMAGE_BYTES = 10 * 1024 * 1024;

export function ProductImagesField({
  existing,
  removedIds,
  newFiles,
  onRemoveExisting,
  onNewFilesChange,
  onError,
}: {
  existing: ProductImage[];
  removedIds: string[];
  newFiles: File[];
  onRemoveExisting: (imageId: string) => void;
  onNewFilesChange: (files: File[]) => void;
  onError: (message: string | null) => void;
}) {
  const inputRef = useRef<HTMLInputElement>(null);
  const keptExisting = existing.filter((image) => !removedIds.includes(image.id));
  const total = keptExisting.length + newFiles.length;

  const previews = useMemo(() => newFiles.map((file) => URL.createObjectURL(file)), [newFiles]);

  useEffect(() => {
    return () => previews.forEach((url) => URL.revokeObjectURL(url));
  }, [previews]);

  function addFiles(list: FileList | null) {
    if (!list) return;
    const accepted: File[] = [];
    for (const file of Array.from(list)) {
      if (!IMAGE_TYPES.split(",").includes(file.type)) {
        onError("Images must be JPG, PNG or WebP.");
        return;
      }
      if (file.size > MAX_IMAGE_BYTES) {
        onError("Each image must be 10MB or smaller.");
        return;
      }
      accepted.push(file);
    }
    const room = MAX_PRODUCT_IMAGES - total;
    if (accepted.length > room) {
      onError(`A product can have up to ${MAX_PRODUCT_IMAGES} images.`);
    } else {
      onError(null);
    }
    onNewFilesChange([...newFiles, ...accepted.slice(0, Math.max(room, 0))]);
    if (inputRef.current) inputRef.current.value = "";
  }

  return (
    <div className="flex flex-col gap-2">
      <Label>
        Images{" "}
        <span className="font-normal text-muted-foreground">
          ({total}/{MAX_PRODUCT_IMAGES}) · the first image is the main one
        </span>
      </Label>
      <input
        ref={inputRef}
        type="file"
        accept={IMAGE_TYPES}
        multiple
        className="sr-only"
        aria-label="Add product images"
        onChange={(event) => addFiles(event.target.files)}
      />
      <div className="grid grid-cols-3 gap-2">
        {keptExisting.map((image, index) => (
          <div key={image.id} className="relative aspect-square overflow-hidden rounded-lg border bg-muted/20">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={image.url} alt={`Product image ${index + 1}`} className="size-full object-cover" />
            <button
              type="button"
              aria-label={`Remove image ${index + 1}`}
              onClick={() => onRemoveExisting(image.id)}
              className="absolute top-1 right-1 flex size-6 items-center justify-center rounded-full bg-background/90 shadow-sm"
            >
              <X className="size-3.5" />
            </button>
          </div>
        ))}
        {newFiles.map((file, index) => (
          <div key={`${file.name}-${index}`} className="relative aspect-square overflow-hidden rounded-lg border bg-muted/20">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={previews[index]} alt={file.name} className="size-full object-cover" />
            <button
              type="button"
              aria-label={`Remove ${file.name}`}
              onClick={() => onNewFilesChange(newFiles.filter((_, position) => position !== index))}
              className="absolute top-1 right-1 flex size-6 items-center justify-center rounded-full bg-background/90 shadow-sm"
            >
              <X className="size-3.5" />
            </button>
          </div>
        ))}
        {total < MAX_PRODUCT_IMAGES ? (
          <button
            type="button"
            onClick={() => inputRef.current?.click()}
            className="flex aspect-square flex-col items-center justify-center gap-1 rounded-lg border-2 border-dashed text-xs text-muted-foreground transition-colors hover:border-ring hover:bg-muted/30"
          >
            <ImagePlus className="size-5" />
            Add images
          </button>
        ) : null}
      </div>
    </div>
  );
}
