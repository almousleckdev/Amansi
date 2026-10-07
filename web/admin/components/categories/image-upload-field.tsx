"use client";

import { useEffect, useMemo, useRef } from "react";
import { ImagePlus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { IMAGE_ACCEPT } from "@/lib/categories/image-problem";

type ImageUploadFieldProps = {
  id: string;
  label: string;
  hint: string;
  file: File | null;
  existingUrl: string | null;
  error: string | null;
  onChange: (file: File | null) => void;
  onRemoveExisting?: () => void;
};

export function ImageUploadField({ id, label, hint, file, existingUrl, error, onChange, onRemoveExisting }: ImageUploadFieldProps) {
  const input = useRef<HTMLInputElement>(null);
  const previewUrl = useMemo(() => (file ? URL.createObjectURL(file) : null), [file]);

  useEffect(() => {
    return () => {
      if (previewUrl) URL.revokeObjectURL(previewUrl);
    };
  }, [previewUrl]);

  const shown = previewUrl ?? existingUrl;

  return (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={id}>{label}</Label>
      <div className="flex items-center gap-4">
        <span className="flex size-20 shrink-0 items-center justify-center overflow-hidden rounded-2xl border bg-muted">
          {shown ? (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={shown} alt={`${label} preview`} className="size-full object-contain" />
          ) : (
            <ImagePlus className="size-6 text-muted-foreground" aria-hidden />
          )}
        </span>
        <div className="flex flex-col items-start gap-1">
          <div className="flex gap-2">
            <Button type="button" variant="outline" size="sm" onClick={() => input.current?.click()}>
              {shown ? `Change ${label.toLowerCase()}` : `Choose ${label.toLowerCase()}`}
            </Button>
            {existingUrl && !file && onRemoveExisting ? (
              <Button type="button" variant="ghost" size="sm" onClick={onRemoveExisting}>
                Remove
              </Button>
            ) : null}
          </div>
          <p className="text-xs text-muted-foreground">{hint}</p>
        </div>
      </div>
      <input
        ref={input}
        id={id}
        type="file"
        accept={IMAGE_ACCEPT}
        className="sr-only"
        onChange={(event) => onChange(event.target.files?.[0] ?? null)}
      />
      {error ? <p className="text-sm text-destructive">{error}</p> : null}
    </div>
  );
}
