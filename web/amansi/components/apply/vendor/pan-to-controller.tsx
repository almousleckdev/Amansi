"use client";

import { useEffect } from "react";
import { useMap } from "@vis.gl/react-google-maps";
import type { LatLng } from "@/lib/apply/vendor/lat-lng";

export function PanToController({ target }: { target: LatLng | null }) {
  const map = useMap();

  useEffect(() => {
    if (map && target) map.panTo(target);
  }, [map, target]);

  return null;
}
