"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { ChevronsUpDown, MapPin } from "lucide-react";
import { clientFetch } from "@/lib/api/client";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { Button } from "@/components/ui/button";

type Location = {
  id: string;
  name: string;
  status: string;
};

const SELECTED_LOCATION_STORAGE_KEY = "amansi_vendor_selected_location";

function readStoredLocationId(): string | null {
  if (typeof window === "undefined") return null;
  try {
    return window.localStorage.getItem(SELECTED_LOCATION_STORAGE_KEY);
  } catch {
    return null;
  }
}

export function LocationSwitcher() {
  const { data: locations } = useQuery({
    queryKey: ["vendor-locations"],
    queryFn: () => clientFetch<Location[]>("/api/vendor/locations"),
  });

  const [storedId, setStoredId] = useState<string | null>(readStoredLocationId);

  const selected = useMemo(() => {
    if (!locations || locations.length === 0) return null;
    const match = storedId ? locations.find((location) => location.id === storedId) : undefined;
    return match ?? locations[0];
  }, [locations, storedId]);

  if (!locations || locations.length === 0 || !selected) {
    return null;
  }

  if (locations.length === 1) {
    return (
      <div className="flex items-center gap-1.5 rounded-md border bg-transparent px-2.5 py-1.5 text-sm text-muted-foreground">
        <MapPin className="size-3.5" />
        <span className="max-w-[10rem] truncate">{selected.name}</span>
      </div>
    );
  }

  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="outline" size="sm" className="gap-1.5">
          <MapPin className="size-3.5" />
          <span className="max-w-[10rem] truncate">{selected.name}</span>
          <ChevronsUpDown className="size-3.5 text-muted-foreground" />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="start" className="w-56">
        {locations.map((location) => (
          <DropdownMenuItem
            key={location.id}
            onSelect={() => {
              setStoredId(location.id);
              try {
                window.localStorage.setItem(SELECTED_LOCATION_STORAGE_KEY, location.id);
              } catch {
                return;
              }
            }}
          >
            {location.name}
          </DropdownMenuItem>
        ))}
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
