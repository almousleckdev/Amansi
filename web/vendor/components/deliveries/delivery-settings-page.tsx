"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { MapPin } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { PageHeader } from "@/components/layout/page-header";
import { useAuth } from "@/components/providers/auth-provider";
import { formatRadius } from "@/lib/restaurant/format-radius";
import { LOCATIONS_KEY, fetchLocations } from "@/lib/restaurant/queries";
import { ApiError } from "@/types/api-error";

export function DeliverySettingsPage() {
  const { can } = useAuth();
  const locations = useQuery({ queryKey: LOCATIONS_KEY, queryFn: fetchLocations });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Delivery Settings"
        description="Naddina riders deliver your orders. The delivery fee is set by the platform. You choose how far each location delivers."
      />

      {locations.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-16 w-full rounded-xl" />
          <Skeleton className="h-16 w-full rounded-xl" />
        </div>
      ) : null}

      {locations.isError ? (
        <ErrorState
          message={locations.error instanceof ApiError ? locations.error.message : undefined}
          onRetry={() => void locations.refetch()}
        />
      ) : null}

      {locations.data && locations.data.length === 0 ? (
        <EmptyState icon={MapPin} title="No locations" description="Add a location to set its delivery radius." />
      ) : null}

      <ul className="flex flex-col gap-3">
        {(locations.data ?? []).map((location) => (
          <li key={location.id} className="flex items-center justify-between gap-4 rounded-xl border bg-card p-4">
            <div className="min-w-0">
              <p className="font-medium">{location.name}</p>
              <p className="truncate text-sm text-muted-foreground">
                {location.address}, {location.city}
              </p>
            </div>
            <div className="shrink-0 text-right">
              <p className="text-sm font-medium">Delivers within {formatRadius(location.deliveryRadiusMeters)}</p>
              {can("LOCATION_MANAGE") ? (
                <Link href="/restaurant/locations" className="text-xs text-primary underline-offset-4 hover:underline">
                  Change radius
                </Link>
              ) : null}
            </div>
          </li>
        ))}
      </ul>
    </div>
  );
}
