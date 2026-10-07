import { ExternalLink } from "lucide-react";

export function ExistingDocumentLink({ url }: { url: string | null }) {
  if (!url) {
    return <p className="text-sm text-destructive">No file on record. Please upload one.</p>;
  }
  return (
    <a
      href={url}
      target="_blank"
      rel="noreferrer"
      className="inline-flex items-center gap-1.5 text-sm text-primary underline-offset-4 hover:underline"
    >
      View the file on record
      <ExternalLink className="size-3.5" />
    </a>
  );
}
