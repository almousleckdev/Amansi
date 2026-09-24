"use client";

import { useEffect, useRef, useState } from "react";
import { APIProvider, Circle, Map, useMap, useMapsLibrary } from "@vis.gl/react-google-maps";
import { MapPin, TriangleAlert } from "lucide-react";
import { Input } from "@/components/ui/input";
import { GOOGLE_MAPS_API_KEY } from "@/lib/config/public-env";
import { cn } from "@/lib/utils";

const BAMAKO_MALI = { lat: 12.6392, lng: -8.0029 };
const SUGGESTION_DEBOUNCE_MS = 250;

type LatLng = { lat: number; lng: number };

export type ResolvedLocation = {
  lat: number;
  lng: number;
  city?: string;
  province?: string;
  address?: string;
};

function extractComponent(
  components: google.maps.GeocoderAddressComponent[] | undefined,
  type: string,
): string | undefined {
  return components?.find((component) => component.types.includes(type))?.long_name;
}

function AddressAutocomplete({ onResolved }: { onResolved: (result: ResolvedLocation) => void }) {
  const placesLibrary = useMapsLibrary("places");
  const geocodingLibrary = useMapsLibrary("geocoding");
  const [query, setQuery] = useState("");
  const [predictions, setPredictions] = useState<google.maps.places.AutocompletePrediction[]>([]);
  const [isOpen, setIsOpen] = useState(false);
  const [searchError, setSearchError] = useState<string | null>(null);
  const debounceRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const sessionTokenRef = useRef<google.maps.places.AutocompleteSessionToken | null>(null);

  useEffect(() => {
    if (placesLibrary && !sessionTokenRef.current) {
      sessionTokenRef.current = new placesLibrary.AutocompleteSessionToken();
    }
  }, [placesLibrary]);

  useEffect(() => {
    if (debounceRef.current) clearTimeout(debounceRef.current);

    if (!placesLibrary || !query.trim()) {
      return;
    }

    debounceRef.current = setTimeout(() => {
      const service = new placesLibrary.AutocompleteService();
      service.getPlacePredictions(
        {
          input: query,
          componentRestrictions: { country: "ml" },
          sessionToken: sessionTokenRef.current ?? undefined,
        },
        (results, status) => {
          const statusText = String(status);
          if (statusText === "REQUEST_DENIED") {
            setSearchError(
              "Address suggestions are unavailable: the Places API is not enabled for this Google Maps key.",
            );
            setPredictions([]);
            return;
          }
          if (statusText !== "OK" || !results) {
            setPredictions([]);
            return;
          }
          setSearchError(null);
          setPredictions(results);
          setIsOpen(true);
        },
      );
    }, SUGGESTION_DEBOUNCE_MS);

    return () => {
      if (debounceRef.current) clearTimeout(debounceRef.current);
    };
  }, [placesLibrary, query]);

  function selectPrediction(prediction: google.maps.places.AutocompletePrediction) {
    if (!geocodingLibrary) return;
    setQuery(prediction.description);
    setIsOpen(false);
    setSearchError(null);

    const geocoder = new geocodingLibrary.Geocoder();
    geocoder.geocode({ placeId: prediction.place_id }, (results, status) => {
      const result = results?.[0];
      if (String(status) !== "OK" || !result) {
        setSearchError("We couldn't load that address. Try another suggestion or use the map directly.");
        return;
      }

      sessionTokenRef.current = placesLibrary ? new placesLibrary.AutocompleteSessionToken() : null;

      onResolved({
        lat: result.geometry.location.lat(),
        lng: result.geometry.location.lng(),
        city:
          extractComponent(result.address_components, "locality") ??
          extractComponent(result.address_components, "administrative_area_level_2"),
        province: extractComponent(result.address_components, "administrative_area_level_1"),
        address: prediction.description,
      });
    });
  }

  return (
    <div className="relative flex flex-col gap-2">
      <Input
        value={query}
        onChange={(event) => setQuery(event.target.value)}
        onFocus={() => predictions.length > 0 && setIsOpen(true)}
        onBlur={() => setTimeout(() => setIsOpen(false), 150)}
        placeholder="Start typing your address, e.g. Rue 123, Hamdallaye, Bamako"
        className="h-11"
      />
      {isOpen && query.trim() && predictions.length > 0 ? (
        <ul className="absolute top-full z-10 mt-1 w-full overflow-hidden rounded-lg border bg-popover shadow-md">
          {predictions.map((prediction) => (
            <li key={prediction.place_id}>
              <button
                type="button"
                onMouseDown={(event) => event.preventDefault()}
                onClick={() => selectPrediction(prediction)}
                className="flex w-full items-start gap-2 px-3 py-2 text-left text-sm hover:bg-muted"
              >
                <MapPin className="mt-0.5 size-4 shrink-0 text-muted-foreground" />
                <span>
                  <span className="font-medium">{prediction.structured_formatting.main_text}</span>{" "}
                  <span className="text-muted-foreground">{prediction.structured_formatting.secondary_text}</span>
                </span>
              </button>
            </li>
          ))}
        </ul>
      ) : null}
      {searchError ? <p className="text-sm text-destructive">{searchError}</p> : null}
    </div>
  );
}

function ResolvedAddress({
  position,
  onAddressResolved,
}: {
  position: LatLng;
  onAddressResolved?: (address: string) => void;
}) {
  const geocodingLibrary = useMapsLibrary("geocoding");
  const [address, setAddress] = useState<string | null>(null);

  useEffect(() => {
    if (!geocodingLibrary) return;
    const geocoder = new geocodingLibrary.Geocoder();
    let cancelled = false;

    geocoder.geocode({ location: position }, (results: google.maps.GeocoderResult[] | null, status) => {
      if (cancelled) return;
      const resolved = String(status) === "OK" && results?.[0] ? results[0].formatted_address : null;
      setAddress(resolved);
      if (resolved) onAddressResolved?.(resolved);
    });

    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [geocodingLibrary, position.lat, position.lng]);

  if (!address) return null;

  return (
    <p className="flex items-start gap-1.5 text-sm text-muted-foreground">
      <MapPin className="mt-0.5 size-4 shrink-0" />
      {address}
    </p>
  );
}

function PanToController({ target }: { target: LatLng | null }) {
  const map = useMap();

  useEffect(() => {
    if (map && target) map.panTo(target);
  }, [map, target]);

  return null;
}

function DraggableMapCanvas({
  position,
  deliveryRadiusMeters,
  panTarget,
  onPositionChange,
}: {
  position: LatLng;
  deliveryRadiusMeters: number;
  panTarget: LatLng | null;
  onPositionChange: (position: LatLng) => void;
}) {
  const [isDragging, setIsDragging] = useState(false);

  return (
    <div className="relative h-72 w-full overflow-hidden rounded-lg border">
      <Map
        defaultCenter={position}
        defaultZoom={15}
        gestureHandling="greedy"
        disableDefaultUI
        zoomControl
        onDragstart={() => setIsDragging(true)}
        onCameraChanged={(event) => {
          onPositionChange(event.detail.center);
        }}
        onDragend={() => setIsDragging(false)}
      >
        <Circle
          center={position}
          radius={deliveryRadiusMeters}
          strokeColor="var(--primary)"
          strokeOpacity={0.4}
          strokeWeight={1}
          fillColor="var(--primary)"
          fillOpacity={0.08}
        />
      </Map>
      <PanToController target={panTarget} />

      <div
        className={cn(
          "pointer-events-none absolute top-1/2 left-1/2 flex -translate-x-1/2 -translate-y-full flex-col items-center transition-transform",
          isDragging && "-translate-y-[calc(100%+6px)]",
        )}
      >
        <MapPin className="size-9 fill-primary text-primary-foreground drop-shadow-md" strokeWidth={1.5} />
      </div>
      <div className="pointer-events-none absolute top-1/2 left-1/2 size-1.5 -translate-x-1/2 -translate-y-1/2 rounded-full bg-foreground/40" />
    </div>
  );
}

export function LocationMapPicker({
  latitude,
  longitude,
  deliveryRadiusMeters,
  onPositionChange,
  onLocationResolved,
  onAddressResolved,
}: {
  latitude: number | null;
  longitude: number | null;
  deliveryRadiusMeters: number;
  onPositionChange: (latitude: number, longitude: number) => void;
  onLocationResolved?: (result: ResolvedLocation) => void;
  onAddressResolved?: (address: string) => void;
}) {
  const position = latitude !== null && longitude !== null ? { lat: latitude, lng: longitude } : BAMAKO_MALI;
  const [panTarget, setPanTarget] = useState<LatLng | null>(null);

  if (!GOOGLE_MAPS_API_KEY) {
    return (
      <div className="flex items-start gap-2 rounded-lg border border-dashed p-4 text-sm text-muted-foreground">
        <TriangleAlert className="mt-0.5 size-4 shrink-0 text-destructive" />
        Map is unavailable: no Google Maps API key is configured for this environment.
      </div>
    );
  }

  return (
    <APIProvider apiKey={GOOGLE_MAPS_API_KEY}>
      <div className="flex flex-col gap-3">
        <AddressAutocomplete
          onResolved={(result) => {
            onPositionChange(result.lat, result.lng);
            onLocationResolved?.(result);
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
        <p className="text-xs text-muted-foreground">
          Search your address above, or drag the map so the pin points exactly at your business.
        </p>
      </div>
    </APIProvider>
  );
}
