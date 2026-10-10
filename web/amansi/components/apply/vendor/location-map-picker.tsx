"use client";

import { TriangleAlert } from "lucide-react";
import { useState } from "react";
import { APIProvider } from "@vis.gl/react-google-maps";
import { BAMAKO_CENTER } from "@/lib/apply/vendor/bamako";
import type { LatLng } from "@/lib/apply/vendor/lat-lng";
import type { ResolvedLocation } from "@/lib/apply/vendor/resolved-location";
import { GOOGLE_MAPS_API_KEY } from "@/lib/config/backend";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { AddressAutocomplete } from "./address-autocomplete";
import { DraggableMapCanvas } from "./draggable-map-canvas";
import { ResolvedAddress } from "./resolved-address";

type LocationMapPickerProps = {
  copy: ApplicationCopy["vendor"]["location"];
  latitude: number | null;
  longitude: number | null;
  deliveryRadiusMeters: number;
  onPositionChange: (latitude: number, longitude: number) => void;
  onLocationResolved: (result: ResolvedLocation) => void;
  onAddressResolved: (address: string) => void;
};

export function LocationMapPicker({
  copy,
  latitude,
  longitude,
  deliveryRadiusMeters,
  onPositionChange,
  onLocationResolved,
  onAddressResolved,
}: LocationMapPickerProps) {
  const position = latitude !== null && longitude !== null ? { lat: latitude, lng: longitude } : BAMAKO_CENTER;
  const [panTarget, setPanTarget] = useState<LatLng | null>(null);

  if (!GOOGLE_MAPS_API_KEY) {
    return (
      <div role="alert" className="flex items-start gap-3 rounded-2xl border border-dashed border-clay-500/60 p-4 text-sm text-muted">
        <TriangleAlert aria-hidden className="mt-0.5 size-4 shrink-0 text-clay-500" />
        {copy.mapUnavailable}
      </div>
    );
  }

  return (
    <APIProvider apiKey={GOOGLE_MAPS_API_KEY}>
      <div className="space-y-3">
        <AddressAutocomplete
          copy={copy}
          onResolved={(result) => {
            onPositionChange(result.lat, result.lng);
            onLocationResolved(result);
            setPanTarget({ lat: result.lat, lng: result.lng });
          }}
        />
        <DraggableMapCanvas
          position={position}
          deliveryRadiusMeters={deliveryRadiusMeters}
          panTarget={panTarget}
          onPositionChange={({ lat, lng }) => onPositionChange(lat, lng)}
        />
        <ResolvedAddress position={position} onAddressResolved={onAddressResolved} />
        <p className="text-sm text-muted">{copy.mapHint}</p>
      </div>
    </APIProvider>
  );
}
