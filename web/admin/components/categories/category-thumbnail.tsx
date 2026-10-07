import { Tag } from "lucide-react";

export function CategoryThumbnail({ url, name }: { url: string | null; name: string }) {
  return (
    <span className="flex size-10 shrink-0 items-center justify-center overflow-hidden rounded-lg border bg-muted">
      {url ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={url} alt={`${name} icon`} className="size-full object-contain" />
      ) : (
        <Tag className="size-4 text-muted-foreground" aria-hidden />
      )}
    </span>
  );
}
