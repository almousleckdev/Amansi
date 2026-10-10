"use client";

import { FileText, Pencil, Upload, X } from "lucide-react";
import Image from "next/image";
import { useEffect, useMemo, useRef, useState } from "react";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import { formatFileSize } from "./format-file-size";

const DEFAULT_ACCEPT = "application/pdf,image/jpeg,image/png";

type FileDropProps = {
  id: string;
  label: string;
  file: File | undefined;
  error?: string;
  accept?: string;
  hint: string;
  common: ApplicationCopy["common"];
  onChange: (file: File | undefined) => void;
};

export function FileDrop({ id, label, file, error, accept = DEFAULT_ACCEPT, hint, common, onChange }: FileDropProps) {
  const input = useRef<HTMLInputElement>(null);
  const [dragging, setDragging] = useState(false);

  const previewUrl = useMemo(() => (file && file.type.startsWith("image/") ? URL.createObjectURL(file) : null), [file]);

  useEffect(() => {
    return () => {
      if (previewUrl) URL.revokeObjectURL(previewUrl);
    };
  }, [previewUrl]);

  return (
    <div>
      <label htmlFor={id} className="mb-2 block text-sm font-semibold text-forest-950">
        {label}
      </label>
      <input ref={input} id={id} type="file" accept={accept} className="sr-only" onChange={(event) => onChange(event.target.files?.[0])} />
      {file ? (
        <div className="space-y-2">
          <div className="group relative flex h-52 items-center justify-center overflow-hidden rounded-2xl border border-line bg-mist">
            <button type="button" onClick={() => input.current?.click()} className="absolute inset-0 z-0" aria-label={`${common.replace}: ${label}`} />
            {previewUrl ? (
              <Image src={previewUrl} alt={file.name} fill unoptimized className="object-contain p-2" />
            ) : (
              <div className="flex flex-col items-center gap-2 text-muted">
                <FileText aria-hidden className="size-12" />
                <span className="text-sm font-semibold">{common.pdfDocument}</span>
              </div>
            )}
            <span className="pointer-events-none absolute inset-0 z-10 flex items-center justify-center bg-forest-950/60 opacity-0 transition group-hover:opacity-100">
              <span className="flex items-center gap-2 rounded-full bg-white px-4 py-2 text-sm font-semibold text-forest-950">
                <Pencil aria-hidden className="size-4" />
                {common.replace}
              </span>
            </span>
            <button
              type="button"
              aria-label={fillTemplate(common.removeFile, { name: file.name })}
              onClick={() => onChange(undefined)}
              className="absolute right-3 top-3 z-20 grid size-8 place-items-center rounded-full bg-white text-forest-950 shadow-md transition hover:bg-clay-500 hover:text-white"
            >
              <X aria-hidden className="size-4" />
            </button>
          </div>
          <p className="truncate text-sm text-muted">
            {file.name} · {formatFileSize(file.size)}
          </p>
        </div>
      ) : (
        <button
          type="button"
          onClick={() => input.current?.click()}
          onDragOver={(event) => {
            event.preventDefault();
            setDragging(true);
          }}
          onDragLeave={() => setDragging(false)}
          onDrop={(event) => {
            event.preventDefault();
            setDragging(false);
            onChange(event.dataTransfer.files[0]);
          }}
          className={`flex h-52 w-full flex-col items-center justify-center gap-2 rounded-2xl border-2 border-dashed px-4 text-center transition hover:border-forest-700 hover:bg-forest-100/50 ${
            dragging ? "border-forest-700 bg-forest-100" : error ? "border-clay-500" : "border-forest-200"
          }`}
        >
          <Upload aria-hidden className="size-8 text-forest-700" />
          <span className="text-sm font-semibold text-forest-950">{common.uploadPrompt}</span>
          <span className="text-xs text-muted">{hint}</span>
        </button>
      )}
      {error ? (
        <p role="alert" className="mt-1.5 text-sm font-medium text-clay-500">
          {error}
        </p>
      ) : null}
    </div>
  );
}
