import { ShoppingBag } from "lucide-react";
import { cn } from "cn";

export function ProductThumbnail({ url, className }: { url: string | null | undefined; className?: string }) {
  if (url) {
    // eslint-disable-next-line @next/next/no-img-element
    return <img src={url} alt="" className={cn("size-10 shrink-0 rounded-md border object-cover", className)} />;
  }
  return (
    <span className={cn("flex size-10 shrink-0 items-center justify-center rounded-md border bg-muted text-muted-foreground", className)}>
      <ShoppingBag className="size-4" />
    </span>
  );
}
