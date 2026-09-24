"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import Image from "next/image";
import { FileText, Pencil, Upload, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { cn } from "@/lib/utils";

const DEFAULT_ACCEPTED_TYPES = "application/pdf,image/jpeg,image/png";

function formatFileSize(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(0)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

export function DocumentUploadCard({
  id,
  label,
  file,
  onChange,
  error,
  accept = DEFAULT_ACCEPTED_TYPES,
  hint = "PDF, JPG or PNG · up to 10MB",
}: {
  id: string;
  label: string;
  file: File | undefined;
  onChange: (file: File | undefined) => void;
  error?: string;
  accept?: string;
  hint?: string;
}) {
  const inputRef = useRef<HTMLInputElement>(null);
  const [isDragging, setIsDragging] = useState(false);

  const previewUrl = useMemo(() => {
    if (!file || !file.type.startsWith("image/")) return null;
    return URL.createObjectURL(file);
  }, [file]);

  useEffect(() => {
    return () => {
      if (previewUrl) URL.revokeObjectURL(previewUrl);
    };
  }, [previewUrl]);

  function handleFiles(fileList: FileList | null) {
    onChange(fileList?.[0]);
  }

  return (
    <div className="flex flex-col gap-2">
      <Label htmlFor={id}>{label}</Label>
      <input
        ref={inputRef}
        id={id}
        type="file"
        accept={accept}
        onChange={(event) => handleFiles(event.target.files)}
        className="sr-only"
      />

      {file ? (
        <div className="flex flex-col gap-2">
          <div
            role="button"
            tabIndex={0}
            onClick={() => inputRef.current?.click()}
            onKeyDown={(event) => {
              if (event.key === "Enter" || event.key === " ") inputRef.current?.click();
            }}
            className="group relative flex h-56 w-full items-center justify-center overflow-hidden rounded-lg border bg-muted/20"
          >
            {previewUrl ? (
              <Image src={previewUrl} alt={file.name} fill unoptimized className="object-contain p-2" />
            ) : (
              <div className="flex flex-col items-center gap-2 text-muted-foreground">
                <FileText className="size-12" />
                <span className="text-sm font-medium">PDF document</span>
              </div>
            )}

            <div className="absolute inset-0 flex items-center justify-center bg-background/80 opacity-0 transition-opacity group-hover:opacity-100 group-focus-visible:opacity-100">
              <span className="flex items-center gap-2 rounded-md bg-foreground px-3 py-1.5 text-sm font-medium text-background">
                <Pencil className="size-4" />
                Replace document
              </span>
            </div>

            <Button
              type="button"
              variant="secondary"
              size="icon"
              aria-label={`Remove ${label}`}
              onClick={(event) => {
                event.stopPropagation();
                onChange(undefined);
              }}
              className="absolute top-2 right-2 size-7 shadow-sm"
            >
              <X className="size-4" />
            </Button>
          </div>
          <p className="truncate text-sm text-muted-foreground">
            {file.name} · {formatFileSize(file.size)}
          </p>
        </div>
      ) : (
        <button
          type="button"
          onClick={() => inputRef.current?.click()}
          onDragOver={(event) => {
            event.preventDefault();
            setIsDragging(true);
          }}
          onDragLeave={() => setIsDragging(false)}
          onDrop={(event) => {
            event.preventDefault();
            setIsDragging(false);
            handleFiles(event.dataTransfer.files);
          }}
          className={cn(
            "flex h-56 flex-col items-center justify-center gap-2 rounded-lg border-2 border-dashed text-center transition-colors hover:border-ring hover:bg-muted/30",
            isDragging && "border-ring bg-muted/40",
            error && "border-destructive",
          )}
        >
          <Upload className="size-8 text-muted-foreground" />
          <p className="text-sm font-medium">Click to upload or drag and drop</p>
          <p className="text-xs text-muted-foreground">{hint}</p>
        </button>
      )}
      {error ? <p className="text-sm text-destructive">{error}</p> : null}
    </div>
  );
}
