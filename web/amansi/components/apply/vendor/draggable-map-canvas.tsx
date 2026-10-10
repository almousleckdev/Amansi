"use client";

import { MapPin } from "lucide-react";
import { useState } from "react";
import { Circle, Map } from "@vis.gl/react-google-maps";
import type { LatLng } from "@/lib/apply/vendor/lat-lng";
import { PanToController } from "./pan-to-controller";

type DraggableMapCanvasProps = {
  position: LatLng;
  deliveryRadiusMeters: number;
  panTarget: LatLng | null;
  onPositionChange: (position: LatLng) => void;
};

const BRAND_GREEN = "#113a2f";

export function DraggableMapCanvas({ position, deliveryRadiusMeters, panTarget, onPositionChange }: DraggableMapCanvasProps) {
  const [dragging, setDragging] = useState(false);

  return (
    <div className="relative h-80 w-full overflow-hidden rounded-2xl border border-line">
      <Map
        defaultCenter={position}
        defaultZoom={15}
        gestureHandling="greedy"
        disableDefaultUI
        zoomControl
        onDragstart={() => setDragging(true)}
        onDragend={() => setDragging(false)}
        onCameraChanged={(event) => onPositionChange(event.detail.center)}
      >
        <Circle center={position} radius={deliveryRadiusMeters} strokeColor={BRAND_GREEN} strokeOpacity={0.5} strokeWeight={1} fillColor={BRAND_GREEN} fillOpacity={0.08} />
      </Map>
      <PanToController target={panTarget} />
      <div
        className={`pointer-events-none absolute left-1/2 top-1/2 flex -translate-x-1/2 -translate-y-full flex-col items-center transition-transform ${dragging ? "-translate-y-[calc(100%+6px)]" : ""}`}
      >
        <MapPin aria-hidden className="size-10 fill-forest-900 text-white drop-shadow-md" strokeWidth={1.5} />
      </div>
      <div className="pointer-events-none absolute left-1/2 top-1/2 size-1.5 -translate-x-1/2 -translate-y-1/2 rounded-full bg-forest-950/40" />
    </div>
  );
}
