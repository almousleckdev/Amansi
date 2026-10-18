"use client";

import { useEffect } from "react";
import { AdvancedMarker, APIProvider, Map, useMap } from "@vis.gl/react-google-maps";
import { useSmoothPosition } from "@/hooks/use-smooth-position";
import { GOOGLE_MAPS_API_KEY } from "@/lib/config/public-env";
import type { MapPosition } from "@/lib/tracking/map-position";

const RIDER_GLIDE_MS = 4_000;
const MAP_ID = process.env.NEXT_PUBLIC_GOOGLE_MAP_ID ?? "DEMO_MAP_ID";
const FRAME_PADDING_PX = 64;

type LiveRiderMapProps = {
  restaurant: MapPosition;
  restaurantName: string;
  rider: MapPosition | null;
};

function FitToBothPins({ restaurant, rider }: { restaurant: MapPosition; rider: MapPosition | null }) {
  const map = useMap();
  const restaurantLat = restaurant.lat;
  const restaurantLng = restaurant.lng;
  const riderLat = rider?.lat ?? null;
  const riderLng = rider?.lng ?? null;
  useEffect(() => {
    if (!map) return;
    const pin = { lat: restaurantLat, lng: restaurantLng };
    if (riderLat === null || riderLng === null) {
      map.setCenter(pin);
      map.setZoom(15);
      return;
    }
    const bounds = new google.maps.LatLngBounds();
    bounds.extend(pin);
    bounds.extend({ lat: riderLat, lng: riderLng });
    map.fitBounds(bounds, FRAME_PADDING_PX);
  }, [map, restaurantLat, restaurantLng, riderLat, riderLng]);
  return null;
}

function RiderMarker({ position }: { position: MapPosition }) {
  return (
    <AdvancedMarker position={position} zIndex={2} title="Rider">
      <div className="size-12 overflow-hidden rounded-full border-2 border-primary bg-background shadow-md">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src="/icons/delivery-rider.jpeg" alt="Rider" className="size-full scale-150 object-cover" />
      </div>
    </AdvancedMarker>
  );
}

export function LiveRiderMap({ restaurant, restaurantName, rider }: LiveRiderMapProps) {
  const smoothRider = useSmoothPosition(rider, RIDER_GLIDE_MS);

  if (!GOOGLE_MAPS_API_KEY) {
    return (
      <div className="flex h-60 items-center justify-center rounded-lg border bg-muted/40 p-4 text-center text-sm text-muted-foreground">
        The map is unavailable because no Google Maps key is configured.
      </div>
    );
  }

  return (
    <div className="h-60 overflow-hidden rounded-lg border">
      <APIProvider apiKey={GOOGLE_MAPS_API_KEY}>
        <Map
          mapId={MAP_ID}
          defaultCenter={restaurant}
          defaultZoom={15}
          disableDefaultUI
          gestureHandling="cooperative"
          clickableIcons={false}
        >
          <AdvancedMarker position={restaurant} title={restaurantName} zIndex={1} />
          {smoothRider ? <RiderMarker position={smoothRider} /> : null}
          <FitToBothPins restaurant={restaurant} rider={rider} />
        </Map>
      </APIProvider>
    </div>
  );
}
