"use client";

import { LiveRiderMap } from "@/components/orders/live-rider-map";
import { useLiveTracking } from "@/hooks/use-live-tracking";
import { useNow } from "@/hooks/use-now";
import { DELIVERY_STATUS_LABELS } from "@/lib/deliveries/delivery-status-labels";
import { isPositionStale } from "@/lib/tracking/is-position-stale";
import { createTrackingSocket, type CreateTrackingSocket } from "@/lib/tracking/create-tracking-socket";

const STALE_CHECK_MS = 5_000;

type LiveTrackingPanelProps = {
  orderId: string;
  createSocket?: CreateTrackingSocket;
};

export function LiveTrackingPanel({ orderId, createSocket = createTrackingSocket }: LiveTrackingPanelProps) {
  const live = useLiveTracking(orderId, createSocket);
  const now = useNow(STALE_CHECK_MS);

  if (!live || live.state.ended !== null) return null;

  const { tracking, state, connected, lastPositionAt } = live;
  const position = state.position;
  return (
    <section className="flex flex-col gap-3 rounded-lg border p-3" aria-label="Live rider tracking">
      <div className="flex items-start justify-between gap-3">
        <div>
          <p className="text-xs font-medium text-muted-foreground">Rider</p>
          <p className="text-sm font-medium">{tracking.driverFirstName ?? "Your rider"}</p>
          <p className="text-xs text-muted-foreground">{DELIVERY_STATUS_LABELS[state.status]}</p>
        </div>
        <p className="text-xs text-muted-foreground" role="status">
          {connected ? "Live" : "Reconnecting…"}
        </p>
      </div>
      {isPositionStale(lastPositionAt, now) ? (
        <p className="text-xs text-muted-foreground">The rider&apos;s position is not updating at the moment.</p>
      ) : null}
      <LiveRiderMap
        restaurant={{ lat: tracking.restaurant.latitude, lng: tracking.restaurant.longitude }}
        restaurantName={tracking.restaurant.name}
        rider={position ? { lat: position.latitude, lng: position.longitude } : null}
      />
    </section>
  );
}
