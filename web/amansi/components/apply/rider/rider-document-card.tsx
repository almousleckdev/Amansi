"use client";

import { CheckCircle2, Loader2, Upload } from "lucide-react";
import { useRef, useState } from "react";
import { clientFetch } from "@/lib/api/client-fetch";
import type { RiderDocumentType } from "@/lib/apply/rider-document-type";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { DOCUMENT_MIME_TYPES, MAX_DOCUMENT_BYTES } from "@/lib/validation/document-file-rules";
import { errorText } from "../shared/error-text";
import { isSessionExpired } from "../shared/session-expired";

type RiderDocumentCardProps = {
  type: RiderDocumentType;
  required: boolean;
  uploaded: boolean;
  copy: ApplicationCopy;
  onUploaded: (type: RiderDocumentType) => void;
  onSessionExpired: () => void;
};

export function RiderDocumentCard({ type, required, uploaded, copy, onUploaded, onSessionExpired }: RiderDocumentCardProps) {
  const input = useRef<HTMLInputElement>(null);
  const [uploading, setUploading] = useState(false);
  const [error, setError] = useState<string>();
  const { documents } = copy.rider;
  const item = documents.items[type];

  async function upload(file: File | undefined) {
    if (!file) return;
    if (file.size > MAX_DOCUMENT_BYTES) return setError(copy.validation.fileTooLarge);
    if (!DOCUMENT_MIME_TYPES.includes(file.type)) return setError(copy.validation.fileType);

    setUploading(true);
    setError(undefined);
    try {
      const formData = new FormData();
      formData.set("file", file);
      await clientFetch(`/api/apply/rider/documents?type=${type}`, { method: "POST", body: formData });
      onUploaded(type);
    } catch (failure) {
      if (isSessionExpired(failure)) onSessionExpired();
      else setError(errorText(failure, copy.common.genericError));
    } finally {
      setUploading(false);
      if (input.current) input.current.value = "";
    }
  }

  return (
    <li className={`rounded-2xl border bg-white p-4 transition ${uploaded ? "border-forest-700" : error ? "border-clay-500" : "border-line"}`}>
      <input ref={input} type="file" accept="application/pdf,image/jpeg,image/png" className="sr-only" aria-label={item.title} onChange={(event) => upload(event.target.files?.[0])} />
      <div className="flex items-center justify-between gap-4">
        <div>
          <p className="font-bold text-forest-950">
            {item.title}
            {!required ? <span className="ml-2 text-xs font-medium text-muted">{documents.optional}</span> : null}
          </p>
          <p className="text-sm text-muted">{item.hint}</p>
        </div>
        <button
          type="button"
          disabled={uploading}
          onClick={() => input.current?.click()}
          className={`inline-flex shrink-0 items-center gap-2 rounded-full px-4 py-2.5 text-sm font-semibold transition disabled:opacity-60 ${
            uploaded ? "bg-forest-100 text-forest-900" : "bg-forest-900 text-white hover:bg-forest-700"
          }`}
        >
          {uploading ? <Loader2 aria-hidden className="size-4 animate-spin" /> : uploaded ? <CheckCircle2 aria-hidden className="size-4" /> : <Upload aria-hidden className="size-4" />}
          {uploading ? documents.uploading : uploaded ? documents.uploaded : documents.choose}
        </button>
      </div>
      {error ? (
        <p role="alert" className="mt-2 text-sm font-medium text-clay-500">
          {error}
        </p>
      ) : null}
    </li>
  );
}
