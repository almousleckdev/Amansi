"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { ErrorState } from "@/components/feedback/error-state";
import { fetchReferralEvents, revokeInvitation } from "@/lib/referrals/queries";
import type { AdminReferral } from "@/lib/referrals/admin-referral";
import { ApiError } from "@/types/api-error";
import { ReasonDialog } from "./reason-dialog";
import { ReferralStatusBadge } from "./referral-status-badge";

type ReferralDetailSheetProps = { referral: AdminReferral | null; canManage: boolean; onClose: () => void };

export function ReferralDetailSheet({ referral, canManage, onClose }: ReferralDetailSheetProps) {
  const [revoking, setRevoking] = useState(false);
  const events = useQuery({
    queryKey: ["growth", "referral-events", referral?.id],
    queryFn: () => fetchReferralEvents((referral as AdminReferral).id),
    enabled: referral !== null,
  });

  return (
    <Sheet open={referral !== null} onOpenChange={(open) => !open && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-lg">
        <SheetHeader>
          <SheetTitle>Referral history</SheetTitle>
          <SheetDescription>Everything that happened, in order.</SheetDescription>
        </SheetHeader>
        {referral ? (
          <div className="flex flex-col gap-4 px-4 pb-6">
            <div className="flex items-center gap-2">
              <ReferralStatusBadge status={referral.status} />
              <span className="text-sm">
                {referral.inviterName ?? "A customer"} → {referral.referredName ?? "a friend"}
              </span>
            </div>
            {events.isLoading ? <Skeleton className="h-24 w-full" /> : null}
            {events.isError ? (
              <ErrorState message={events.error instanceof ApiError ? events.error.message : undefined} onRetry={() => void events.refetch()} />
            ) : null}
            {events.data ? (
              <ol className="flex flex-col gap-2" aria-label="Events">
                {events.data.map((event, index) => (
                  <li key={`${event.type}-${index}`} className="rounded-lg border p-3 text-sm">
                    <p className="font-medium">{event.type.replaceAll("_", " ").toLowerCase()}</p>
                    <p className="text-xs text-muted-foreground">
                      {new Date(event.createdAt).toLocaleString()} · {event.actorType.toLowerCase()}
                      {event.detail ? ` · ${event.detail}` : ""}
                    </p>
                  </li>
                ))}
              </ol>
            ) : null}
            {canManage ? (
              <div>
                <Button type="button" variant="outline" onClick={() => setRevoking(true)}>
                  Stop this invitation taking new friends
                </Button>
              </div>
            ) : null}
          </div>
        ) : null}
      </SheetContent>
      {referral && revoking ? (
        <ReasonDialog
          title="Stop this invitation"
          description="The QR code stops working for new friends. Friends who already joined keep their referral."
          confirmLabel="Stop invitation"
          successMessage="The invitation was stopped."
          perform={(reason) => revokeInvitation(referral.invitationId, reason)}
          onClose={() => setRevoking(false)}
        />
      ) : null}
    </Sheet>
  );
}
