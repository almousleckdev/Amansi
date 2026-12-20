"use client";

import { useEffect, useRef, useState } from "react";
import { interpolatePosition } from "@/lib/tracking/interpolate-position";
import type { MapPosition } from "@/lib/tracking/map-position";

export function useSmoothPosition(target: MapPosition | null, durationMs: number): MapPosition | null {
  const [shown, setShown] = useState<MapPosition | null>(target);
  const shownRef = useRef<MapPosition | null>(target);
  const lat = target?.lat ?? null;
  const lng = target?.lng ?? null;

  useEffect(() => {
    if (lat === null || lng === null) {
      shownRef.current = null;
      return;
    }
    const destination = { lat, lng };
    const from = shownRef.current ?? destination;
    const startedAt = performance.now();
    let frame: number | null = null;
    const step = (now: number) => {
      const progress = durationMs <= 0 ? 1 : (now - startedAt) / durationMs;
      const next = interpolatePosition(from, destination, progress);
      shownRef.current = next;
      setShown(next);
      frame = progress < 1 ? requestAnimationFrame(step) : null;
    };
    frame = requestAnimationFrame(step);
    return () => {
      if (frame !== null) cancelAnimationFrame(frame);
    };
  }, [lat, lng, durationMs]);

  return target === null ? null : (shown ?? target);
}
