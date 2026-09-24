"use client";

import { ExternalLink, FileText } from "lucide-react";

function isPdf(url: string): boolean {
  return url.toLowerCase().split("?")[0].endsWith(".pdf");
}

export function VendorDocument({ label, url }: { label: string; url: string | null }) {
  return (
    <div className="flex flex-col gap-2">
      <p className="text-sm font-medium">{label}</p>
      {url ? (
        <a
          href={url}
          target="_blank"
          rel="noopener noreferrer"
          className="group relative flex h-56 items-center justify-center overflow-hidden rounded-lg border bg-muted/20"
        >
          {isPdf(url) ? (
            <div className="flex flex-col items-center gap-2 text-muted-foreground">
              <FileText className="size-12" />
              <span className="text-sm">PDF document</span>
            </div>
          ) : (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={url} alt={label} className="size-full object-contain p-2" />
          )}
          <span className="absolute right-2 bottom-2 flex items-center gap-1 rounded-md bg-background/90 px-2 py-1 text-xs opacity-0 shadow-sm transition-opacity group-hover:opacity-100">
            <ExternalLink className="size-3" />
            Open full size
          </span>
        </a>
      ) : (
        <div className="flex h-24 items-center justify-center rounded-lg border border-dashed text-sm text-muted-foreground">
          Not provided
        </div>
      )}
    </div>
  );
}
