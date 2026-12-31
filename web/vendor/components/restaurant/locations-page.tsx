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
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { BookingSetupSheet } from "@/components/restaurant/booking-setup/booking-setup-sheet";
import { LocationFormSheet } from "@/components/restaurant/location-form-sheet";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { LOCATIONS_KEY, fetchLocations } from "@/lib/restaurant/queries";
import type { LocationStatus } from "@/lib/restaurant/location-status";
import type { RestaurantLocation } from "@/lib/restaurant/restaurant-location";
import { cn } from "@/lib/utils";
import { ApiError } from "@/types/api-error";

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

  const [tablesOf, setTablesOf] = useState<RestaurantLocation | null>(null);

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
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Locations"
        description="Where you serve customers. Manage details and availability."
        actions={canManage ? (
          <Button onClick={() => setEditing({ kind: "new" })}>
            <Plus className="size-4" />
            New location
          </Button>
        ) : null}
      />

      {locations.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-24 w-full rounded-2xl" />
          <Skeleton className="h-24 w-full rounded-2xl" />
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
          <li key={location.id} className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
            <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div className="flex items-start gap-3">
              <span
                className={cn("mt-1.5 size-2.5 shrink-0 rounded-full", location.status === "OPEN" ? "bg-success" : "bg-muted-foreground/40")}
                aria-hidden
              />
              <div className="min-w-0">
                <div className="flex flex-wrap items-center gap-2">
                  <p className="font-display text-lg font-semibold">{location.name}</p>
                  <Badge variant={location.status === "OPEN" ? "default" : "secondary"}>{STATUS_LABELS[location.status]}</Badge>
                </div>
                <p className="text-sm text-muted-foreground">
                  {location.address}, {location.city}, {location.province}
                </p>
              </div>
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
                <Button size="sm" variant="outline" onClick={() => setTablesOf(location)}>
                  Tables and rules
                </Button>
                <Button size="sm" variant="outline" onClick={() => setEditing({ kind: "edit", locationId: location.id })}>
                  Edit
                </Button>
              </div>
            ) : null}
            </div>
          </li>
        ))}
      </ul>

      <LocationFormSheet
        open={editing.kind === "new" || (editing.kind === "edit" && edited !== null)}
        location={edited}
        onClose={() => setEditing({ kind: "closed" })}
      />

      {tablesOf ? <BookingSetupSheet location={tablesOf} onClose={() => setTablesOf(null)} /> : null}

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
