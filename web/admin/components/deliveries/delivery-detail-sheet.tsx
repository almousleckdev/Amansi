"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { DetailField, DetailSection } from "@/components/detail/detail-parts";
import { ArrivalProofSection } from "@/components/deliveries/arrival-proof-section";
import { AssignDriverDialog } from "@/components/deliveries/assign-driver-dialog";
import { DeliveryCodeRecoveryDialog } from "@/components/deliveries/delivery-code-recovery-dialog";
import { DELIVERIES_KEY, redispatchDelivery } from "@/lib/deliveries/queries";
import {
  DELIVERY_STATUS_LABELS,
  TIMELINE_STEPS,
  deliveryNeedsRider,
  deliveryStatusVariant,
} from "@/lib/deliveries/presentation";
import type { AdminDelivery } from "@/lib/deliveries/admin-delivery";
import type { DeliveryCodeRecovery } from "@/lib/deliveries/delivery-code-recovery";
import { formatMoney } from "@/lib/orders/presentation";
import { ApiError } from "@/types/api-error";

type DeliveryDetailSheetProps = {
  delivery: AdminDelivery | null;
  riderName: string | null;
  canManage: boolean;
  onClose: () => void;
};

export function DeliveryDetailSheet({ delivery, riderName, canManage, onClose }: DeliveryDetailSheetProps) {
  const queryClient = useQueryClient();
  const [assigning, setAssigning] = useState(false);
  const [recovery, setRecovery] = useState<DeliveryCodeRecovery | null>(null);

  const redispatch = useMutation({
    mutationFn: () => redispatchDelivery((delivery as AdminDelivery).id),
    onSuccess: async () => {
      toast.success("Offers sent again.");
      await queryClient.invalidateQueries({ queryKey: DELIVERIES_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not send the offers again."),
  });

  return (
    <Sheet open={delivery !== null} onOpenChange={(open) => !open && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-lg">
        <SheetHeader>
          <SheetTitle>{delivery?.orderReference ?? "Delivery"}</SheetTitle>
          <SheetDescription>Delivery details</SheetDescription>
        </SheetHeader>

        {delivery ? (
          <div className="flex flex-col gap-4 px-4 pb-6">
            <Badge variant={deliveryStatusVariant(delivery.status)} className="w-fit">
              {DELIVERY_STATUS_LABELS[delivery.status]}
            </Badge>

            {delivery.codeLocked ? (
              <p className="rounded-lg border border-destructive/40 bg-destructive/5 p-3 text-sm text-destructive">
                The rider entered a wrong delivery code {delivery.deliveryCodeFailures} times and is locked out. Call the
                customer, the rider and the restaurant below, then unlock the code or complete the delivery.
              </p>
            ) : null}

            <DetailSection title="Rider">
              <DetailField label="Rider" value={riderName ?? "Nobody yet"} />
              <DetailField label="Offers made" value={String(delivery.offersMade)} />
            </DetailSection>

            <DetailSection title="Pickup">
              <DetailField label="Restaurant" value={delivery.pickup.name} />
              <DetailField label="Address" value={delivery.pickup.address} />
              <DetailField label="Phone" value={delivery.pickup.phoneNumber} />
            </DetailSection>

            <DetailSection title="Drop-off">
              <DetailField label="Landmark" value={delivery.dropoff.landmark} />
              <DetailField label="Address" value={delivery.dropoff.address} />
              <DetailField label="Recipient" value={delivery.dropoff.recipientName} />
              <DetailField label="Phone" value={delivery.dropoff.recipientPhone} />
              <DetailField label="Note" value={delivery.dropoff.note} />
            </DetailSection>

            <DetailSection title="Money">
              <DetailField label="Delivery fee" value={formatMoney(delivery.deliveryFee)} />
              <DetailField label="Rider earns" value={formatMoney(delivery.driverEarning)} />
            </DetailSection>

            <DetailSection title="Progress">
              <DetailField label="Created" value={new Date(delivery.createdAt).toLocaleString()} />
              {TIMELINE_STEPS.map((step) => (
                <DetailField
                  key={step}
                  label={DELIVERY_STATUS_LABELS[step]}
                  value={delivery.reachedAt[step] ? new Date(delivery.reachedAt[step]).toLocaleString() : null}
                />
              ))}
            </DetailSection>

            {delivery.status === "DELIVERED" ? <ArrivalProofSection deliveryId={delivery.id} /> : null}

            {canManage && delivery.codeLocked ? (
              <div className="flex flex-wrap gap-2">
                <Button onClick={() => setRecovery("unlock")}>Unlock code</Button>
                <Button variant="destructive" onClick={() => setRecovery("force-complete")}>
                  Complete without code
                </Button>
              </div>
            ) : null}

            {canManage && deliveryNeedsRider(delivery.status) ? (
              <div className="flex flex-wrap gap-2">
                <Button onClick={() => redispatch.mutate()} disabled={redispatch.isPending}>
                  Send offers again
                </Button>
                <Button variant="outline" onClick={() => setAssigning(true)}>
                  Assign a rider
                </Button>
              </div>
            ) : null}
          </div>
        ) : null}

        {delivery && recovery ? (
          <DeliveryCodeRecoveryDialog
            delivery={delivery}
            recovery={recovery}
            onClose={() => {
              setRecovery(null);
              onClose();
            }}
          />
        ) : null}

        {delivery && assigning ? (
          <AssignDriverDialog
            delivery={delivery}
            onClose={() => {
              setAssigning(false);
              onClose();
            }}
          />
        ) : null}
      </SheetContent>
    </Sheet>
  );
}
