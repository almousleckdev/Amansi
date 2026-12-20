import { Store } from "lucide-react";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import type { BusinessProfile } from "@/lib/restaurant/business-profile";

export function BusinessPreviewCard({ profile }: { profile: BusinessProfile }) {
  return (
    <section aria-label="How customers see your restaurant" className="overflow-hidden rounded-2xl border bg-card shadow-xs">
      <div className="relative h-28 bg-muted">
        {profile.coverImageUrl ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={profile.coverImageUrl} alt="" className="size-full object-cover" />
        ) : (
          <span className="flex size-full items-center justify-center text-muted-foreground">
            <Store className="size-8" aria-hidden />
          </span>
        )}
      </div>
      <div className="relative px-4 pb-4">
        <Avatar className="-mt-8 size-14 border-4 border-card bg-card">
          {profile.logoUrl ? <AvatarImage src={profile.logoUrl} alt={`${profile.displayName} logo`} className="object-contain" /> : null}
          <AvatarFallback className="font-display text-lg">{profile.displayName.charAt(0).toUpperCase()}</AvatarFallback>
        </Avatar>
        <p className="mt-2 font-display text-lg font-semibold">{profile.displayName}</p>
        <p className="mt-1 line-clamp-3 text-sm text-muted-foreground">
          {profile.description ?? "Add a description so customers know what to expect."}
        </p>
      </div>
      <p className="border-t bg-muted/40 px-4 py-2 text-xs text-muted-foreground">How customers see you in the Naddina app.</p>
    </section>
  );
}
