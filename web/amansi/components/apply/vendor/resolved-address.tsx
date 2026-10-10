"use client";

import { MapPin } from "lucide-react";
import { useEffect, useRef, useState } from "react";
import { useMapsLibrary } from "@vis.gl/react-google-maps";
import type { LatLng } from "@/lib/apply/vendor/lat-lng";

type ResolvedAddressProps = {
  position: LatLng;
  onAddressResolved?: (address: string) => void;
};

export function ResolvedAddress({ position, onAddressResolved }: ResolvedAddressProps) {
  const geocodingLibrary = useMapsLibrary("geocoding");
  const [address, setAddress] = useState<string | null>(null);
  const callback = useRef(onAddressResolved);
  const { lat, lng } = position;

  useEffect(() => {
    callback.current = onAddressResolved;
  });

  useEffect(() => {
    if (!geocodingLibrary) return;
    let cancelled = false;
    new geocodingLibrary.Geocoder().geocode({ location: { lat, lng } }, (results, status) => {
      if (cancelled) return;
      const resolved = String(status) === "OK" && results?.[0] ? results[0].formatted_address : null;
      setAddress(resolved);
      if (resolved) callback.current?.(resolved);
    });
    return () => {
      cancelled = true;
    };
  }, [geocodingLibrary, lat, lng]);

  if (!address) return null;
  return (
    <p className="flex items-start gap-2 text-sm text-muted">
      <MapPin aria-hidden className="mt-0.5 size-4 shrink-0 text-forest-700" />
      {address}
    </p>
  );
}
