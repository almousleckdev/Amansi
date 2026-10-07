"use client";

import { useEffect } from "react";
import { APIProvider, Map, Marker, useMap } from "@vis.gl/react-google-maps";
import { TriangleAlert } from "lucide-react";
import { GOOGLE_MAPS_API_KEY } from "@/lib/config/public-env";
import { mapPinOf } from "@/lib/deliveries/map";
import type { AdminDelivery } from "@/lib/deliveries/admin-delivery";

const BAMAKO = { lat: 12.6392, lng: -8.0029 };

function FitToPins({ pins }: { pins: { position: { lat: number; lng: number } }[] }) {
  const map = useMap();

  useEffect(() => {
    if (!map || pins.length === 0) return;
    const bounds = new google.maps.LatLngBounds();
    for (const pin of pins) bounds.extend(pin.position);
    map.fitBounds(bounds, 64);
  }, [map, pins]);

  return null;
}

type LiveMapProps = {
  deliveries: AdminDelivery[];
  onSelect: (delivery: AdminDelivery) => void;
};

export function LiveMap({ deliveries, onSelect }: LiveMapProps) {
  if (!GOOGLE_MAPS_API_KEY) {
    return (
      <div role="alert" className="flex items-center gap-2 rounded-2xl border border-attention/40 bg-attention-soft/50 p-4 text-sm">
        <TriangleAlert className="size-4 shrink-0" aria-hidden />
        The map needs a Google Maps key. Set NEXT_PUBLIC_GOOGLE_MAPS_API_KEY for the admin panel.
      </div>
    );
  }

  const pins = deliveries.map((delivery) => ({ delivery, ...mapPinOf(delivery) }));

  return (
    <div className="h-80 overflow-hidden rounded-2xl border" aria-label="Map of the live deliveries">
      <APIProvider apiKey={GOOGLE_MAPS_API_KEY}>
        <Map defaultCenter={BAMAKO} defaultZoom={12} gestureHandling="cooperative" disableDefaultUI zoomControl>
          <FitToPins pins={pins} />
          {pins.map((pin) => (
            <Marker
              key={pin.delivery.id}
              position={pin.position}
              title={`${pin.delivery.orderReference}: ${pin.title}`}
              label={pin.label}
              onClick={() => onSelect(pin.delivery)}
            />
          ))}
        </Map>
      </APIProvider>
    </div>
  );
}
