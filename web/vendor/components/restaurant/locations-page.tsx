"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2, MapPin, Plus } from "lucide-react";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { BookingCapacityControl } from "@/components/restaurant/booking-capacity-control";
import { LocationFormSheet } from "@/components/restaurant/location-form-sheet";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { LOCATIONS_KEY, fetchLocations } from "@/lib/restaurant/queries";
import type { LocationStatus, RestaurantLocation } from "@/lib/restaurant/types";
import { ApiError } from "@/types/api";

const STATUS_LABELS: Record<LocationStatus, string> = {
  OPEN: "Open",
  CLOSED: "Closed",
  TEMPORARILY_UNAVAILABLE: "Temporarily unavailable",
};

type StatusAction = "open" | "close" | "temporarily-unavailable";

const CONFIRM_COPY: Record<Exclude<StatusAction, "open">, { title: string; description: string; confirm: string }> = {
  close: {
    title: "Close this location?",
    description: "Customers will not be able to order from it until you open it again.",
    confirm: "Close",
  },
  "temporarily-unavailable": {
    title: "Mark as temporarily unavailable?",
    description: "Customers will see this location as unavailable. You can open it again at any time.",
    confirm: "Mark unavailable",
  },
};

type Editing = { kind: "closed" } | { kind: "new" } | { kind: "edit"; locationId: string };

export function LocationsPage() {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const canManage = can("LOCATION_MANAGE");
  const [editing, setEditing] = useState<Editing>({ kind: "closed" });
  const [pending, setPending] = useState<{ location: RestaurantLocation; action: Exclude<StatusAction, "open"> } | null>(null);

  const locations = useQuery({ queryKey: LOCATIONS_KEY, queryFn: fetchLocations });
  const edited = editing.kind === "edit" ? (locations.data ?? []).find((location) => location.id === editing.locationId) ?? null : null;

  const statusMutation = useMutation({
    mutationFn: ({ locationId, action }: { locationId: string; action: StatusAction }) =>
      clientFetch(`/api/restaurant/locations/${locationId}/${action}`, { method: "POST" }),
    onSuccess: async () => {
      toast.success("Location updated.");
      await queryClient.invalidateQueries({ queryKey: LOCATIONS_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the location."),
    onSettled: () => setPending(null),
  });

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Locations</h1>
          <p className="text-sm text-muted-foreground">Where you serve customers. Manage details and availability.</p>
        </div>
        {canManage ? (
          <Button onClick={() => setEditing({ kind: "new" })}>
            <Plus className="size-4" />
            New location
          </Button>
        ) : null}
      </div>

      {locations.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-24 w-full" />
          <Skeleton className="h-24 w-full" />
        </div>
      ) : null}

      {locations.isError ? (
        <ErrorState
          message={locations.error instanceof ApiError ? locations.error.message : undefined}
          onRetry={() => void locations.refetch()}
        />
      ) : null}

      {locations.data && locations.data.length === 0 ? (
        <EmptyState icon={MapPin} title="No locations" description="Add a location so customers can find you." />
      ) : null}

      <ul className="flex flex-col gap-3">
        {(locations.data ?? []).map((location) => (
          <li key={location.id} className="flex flex-col gap-3 rounded-lg border p-4">
            <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div>
              <div className="flex items-center gap-2">
                <p className="font-medium">{location.name}</p>
                <Badge variant={location.status === "OPEN" ? "default" : "secondary"}>{STATUS_LABELS[location.status]}</Badge>
              </div>
              <p className="text-sm text-muted-foreground">
                {location.address}, {location.city}, {location.province}
              </p>
              <p className="text-xs text-muted-foreground">Delivers within {location.deliveryRadiusMeters} m</p>
            </div>
            {canManage ? (
              <div className="flex flex-wrap gap-2">
                {location.status !== "OPEN" ? (
                  <Button
                    size="sm"
                    disabled={statusMutation.isPending}
                    onClick={() => statusMutation.mutate({ locationId: location.id, action: "open" })}
                  >
                    Open
                  </Button>
                ) : (
                  <>
                    <Button size="sm" variant="outline" onClick={() => setPending({ location, action: "temporarily-unavailable" })}>
                      Mark unavailable
                    </Button>
                    <Button size="sm" variant="outline" onClick={() => setPending({ location, action: "close" })}>
                      Close
                    </Button>
                  </>
                )}
                <Button size="sm" variant="outline" onClick={() => setEditing({ kind: "edit", locationId: location.id })}>
                  Edit
                </Button>
              </div>
            ) : null}
            </div>
            <BookingCapacityControl location={location} canManage={canManage} />
          </li>
        ))}
      </ul>

      <LocationFormSheet
        open={editing.kind === "new" || (editing.kind === "edit" && edited !== null)}
        location={edited}
        onClose={() => setEditing({ kind: "closed" })}
      />

      <AlertDialog open={pending !== null} onOpenChange={(open) => !open && setPending(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{pending ? CONFIRM_COPY[pending.action].title : ""}</AlertDialogTitle>
            <AlertDialogDescription>{pending ? CONFIRM_COPY[pending.action].description : ""}</AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={statusMutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={statusMutation.isPending}
              onClick={(event) => {
                event.preventDefault();
                if (pending) statusMutation.mutate({ locationId: pending.location.id, action: pending.action });
              }}
            >
              {statusMutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {pending ? CONFIRM_COPY[pending.action].confirm : ""}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
