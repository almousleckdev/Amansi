"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { ORDERS_KEY, ORDERS_REFETCH_INTERVAL_MS } from "@/lib/orders/queries";
import { applyTrackingEvent } from "@/lib/tracking/apply-tracking-event";
import { initialTrackingState } from "@/lib/tracking/initial-tracking-state";
import type { LiveTracking } from "@/lib/tracking/live-tracking";
import type { LiveTrackingOverlay } from "@/lib/tracking/live-tracking-overlay";
import { fetchVendorTracking } from "@/lib/tracking/tracking-api";
import type { CreateTrackingSocket } from "@/lib/tracking/create-tracking-socket";
import { ApiError } from "@/types/api-error";

export const TRACKING_KEY = ["delivery-tracking"] as const;

function isNotFound(error: unknown): boolean {
  return error instanceof ApiError && error.status === 404;
}

export function useLiveTracking(orderId: string, createSocket: CreateTrackingSocket): LiveTracking | null {
  const queryClient = useQueryClient();
  const [connected, setConnected] = useState(false);
  const [overlay, setOverlay] = useState<LiveTrackingOverlay | null>(null);
  const [lastPositionAt, setLastPositionAt] = useState<number | null>(null);

  const query = useQuery({
    queryKey: [...TRACKING_KEY, orderId],
    queryFn: () => fetchVendorTracking(orderId),
    retry: (failureCount, error) => !isNotFound(error) && failureCount < 2,
    refetchInterval: connected ? false : ORDERS_REFETCH_INTERVAL_MS,
  });
  const tracking = isNotFound(query.error) ? undefined : query.data;
  const deliveryId = tracking?.deliveryId;
  const basedOn = query.dataUpdatedAt;

  const baseState = useMemo(() => (tracking ? initialTrackingState(tracking) : null), [tracking]);
  const latest = useRef({ baseState, basedOn });
  useEffect(() => {
    latest.current = { baseState, basedOn };
  }, [baseState, basedOn]);

  useEffect(() => {
    if (!deliveryId) return;
    const socket = createSocket(deliveryId);
    const stopEvents = socket.onEvent((event) => {
      setOverlay((current) => {
        const known = latest.current;
        const base =
          current?.deliveryId === deliveryId && current.basedOn === known.basedOn ? current.state : known.baseState;
        return base ? { deliveryId, basedOn: known.basedOn, state: applyTrackingEvent(base, event) } : current;
      });
      if (event.type === "POSITION") setLastPositionAt(Date.now());
      if (event.type === "ENDED") void queryClient.invalidateQueries({ queryKey: ORDERS_KEY });
    });
    const stopConnection = socket.onConnection(setConnected);
    socket.start();
    return () => {
      stopEvents();
      stopConnection();
      setConnected(false);
      void socket.stop();
    };
  }, [deliveryId, createSocket, queryClient]);

  if (!tracking || !baseState) return null;
  const live = overlay?.deliveryId === tracking.deliveryId && overlay.basedOn === basedOn ? overlay.state : baseState;
  return { tracking, state: live, connected, lastPositionAt };
}
