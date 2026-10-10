"use client";

import { MapPin } from "lucide-react";
import { useEffect, useRef, useState } from "react";
import { useMapsLibrary } from "@vis.gl/react-google-maps";
import { extractAddressComponent } from "@/lib/apply/vendor/extract-address-component";
import type { ResolvedLocation } from "@/lib/apply/vendor/resolved-location";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { CONTROL_BASE, CONTROL_VALID } from "../shared/control-classes";

const SUGGESTION_DEBOUNCE_MS = 250;

type AddressAutocompleteProps = {
  copy: ApplicationCopy["vendor"]["location"];
  onResolved: (result: ResolvedLocation) => void;
};

export function AddressAutocomplete({ copy, onResolved }: AddressAutocompleteProps) {
  const placesLibrary = useMapsLibrary("places");
  const geocodingLibrary = useMapsLibrary("geocoding");
  const [query, setQuery] = useState("");
  const [predictions, setPredictions] = useState<google.maps.places.AutocompletePrediction[]>([]);
  const [open, setOpen] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const sessionToken = useRef<google.maps.places.AutocompleteSessionToken | null>(null);

  useEffect(() => {
    if (placesLibrary && !sessionToken.current) sessionToken.current = new placesLibrary.AutocompleteSessionToken();
  }, [placesLibrary]);

  useEffect(() => {
    if (timer.current) clearTimeout(timer.current);
    if (!placesLibrary || !query.trim()) return;

    timer.current = setTimeout(() => {
      new placesLibrary.AutocompleteService().getPlacePredictions(
        { input: query, componentRestrictions: { country: "ml" }, sessionToken: sessionToken.current ?? undefined },
        (results, status) => {
          const statusText = String(status);
          if (statusText === "REQUEST_DENIED") {
            setMessage(copy.searchUnavailable);
            setPredictions([]);
            return;
          }
          if (statusText !== "OK" || !results) {
            setPredictions([]);
            return;
          }
          setMessage(null);
          setPredictions(results);
          setOpen(true);
        },
      );
    }, SUGGESTION_DEBOUNCE_MS);

    return () => {
      if (timer.current) clearTimeout(timer.current);
    };
  }, [placesLibrary, query, copy.searchUnavailable]);

  function select(prediction: google.maps.places.AutocompletePrediction) {
    if (!geocodingLibrary) return;
    setQuery(prediction.description);
    setOpen(false);
    setMessage(null);

    new geocodingLibrary.Geocoder().geocode({ placeId: prediction.place_id }, (results, status) => {
      const result = results?.[0];
      if (String(status) !== "OK" || !result) {
        setMessage(copy.searchFailed);
        return;
      }
      sessionToken.current = placesLibrary ? new placesLibrary.AutocompleteSessionToken() : null;
      onResolved({
        lat: result.geometry.location.lat(),
        lng: result.geometry.location.lng(),
        city: extractAddressComponent(result.address_components, "locality") ?? extractAddressComponent(result.address_components, "administrative_area_level_2"),
        province: extractAddressComponent(result.address_components, "administrative_area_level_1"),
        address: prediction.description,
      });
    });
  }

  return (
    <div className="relative">
      <input
        value={query}
        onChange={(event) => setQuery(event.target.value)}
        onFocus={() => predictions.length > 0 && setOpen(true)}
        onBlur={() => setTimeout(() => setOpen(false), 150)}
        placeholder={copy.searchPlaceholder}
        aria-label={copy.address}
        className={`${CONTROL_BASE} ${CONTROL_VALID}`}
      />
      {open && query.trim() && predictions.length > 0 ? (
        <ul className="absolute top-full z-20 mt-2 w-full overflow-hidden rounded-2xl border border-line bg-white shadow-xl">
          {predictions.map((prediction) => (
            <li key={prediction.place_id}>
              <button
                type="button"
                onMouseDown={(event) => event.preventDefault()}
                onClick={() => select(prediction)}
                className="flex w-full items-start gap-3 px-4 py-3 text-left text-sm transition hover:bg-mist"
              >
                <MapPin aria-hidden className="mt-0.5 size-4 shrink-0 text-forest-700" />
                <span>
                  <span className="font-semibold text-forest-950">{prediction.structured_formatting.main_text}</span>{" "}
                  <span className="text-muted">{prediction.structured_formatting.secondary_text}</span>
                </span>
              </button>
            </li>
          ))}
        </ul>
      ) : null}
      {message ? (
        <p role="status" className="mt-2 text-sm font-medium text-clay-500">
          {message}
        </p>
      ) : null}
    </div>
  );
}
