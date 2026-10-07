"use client";

import { useMemo, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Clock, Loader2 } from "lucide-react";
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { OpeningHoursEditor } from "@/components/forms/opening-hours-editor";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { toApiHours, toDayHours } from "@/lib/restaurant/hours";
import { LOCATIONS_KEY, fetchLocations } from "@/lib/restaurant/queries";
import type { RestaurantLocation } from "@/lib/restaurant/restaurant-location";
import { INVALID_HOURS_MESSAGE, NO_OPEN_DAY_MESSAGE, openingHoursIssues } from "@/lib/validation/registration-schema";
import { type DayHours } from "@/lib/validation/day-hours";
import { ApiError } from "@/types/api-error";

function HoursForm({ location, canManage }: { location: RestaurantLocation; canManage: boolean }) {
  const queryClient = useQueryClient();
  const [hours, setHours] = useState<DayHours[]>(() => toDayHours(location.openingHours));
  const [noOpenDayError, setNoOpenDayError] = useState(false);
  const [dayErrors, setDayErrors] = useState<(string | undefined)[]>([]);

  const mutation = useMutation({
    mutationFn: (days: DayHours[]) =>
      clientFetch(`/api/restaurant/locations/${location.id}/opening-hours`, {
        method: "PUT",
        body: { openingHours: toApiHours(days) },
      }),
    onSuccess: async () => {
      toast.success("Opening hours updated.");
      await queryClient.invalidateQueries({ queryKey: LOCATIONS_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the opening hours."),
  });

  function handleSave() {
    const issues = openingHoursIssues(hours);
    setNoOpenDayError(issues.noOpenDay);
    setDayErrors(hours.map((_, index) => (issues.invalidDayIndexes.includes(index) ? INVALID_HOURS_MESSAGE : undefined)));
    if (issues.noOpenDay || issues.invalidDayIndexes.length > 0) return;
    mutation.mutate(hours);
  }

  return (
    <div className="flex flex-col gap-4 rounded-2xl border bg-card p-5">
      <fieldset disabled={!canManage} className="min-w-0">
        <OpeningHoursEditor value={hours} onChange={setHours} errors={dayErrors} />
      </fieldset>
      {noOpenDayError ? <p className="text-sm text-destructive">{NO_OPEN_DAY_MESSAGE}</p> : null}
      <p className="text-xs text-muted-foreground">
        A closing time earlier than the opening time means the location closes the next day.
      </p>
      {canManage ? (
        <Button className="self-start" disabled={mutation.isPending} onClick={handleSave}>
          {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
          Save opening hours
        </Button>
      ) : null}
    </div>
  );
}

export function OpeningHoursPage() {
  const { can } = useAuth();
  const canManage = can("LOCATION_MANAGE");
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const locations = useQuery({ queryKey: LOCATIONS_KEY, queryFn: fetchLocations });

  const selected = useMemo(() => {
    const list = locations.data ?? [];
    return list.find((location) => location.id === selectedId) ?? list[0] ?? null;
  }, [locations.data, selectedId]);

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Opening hours" description="Set the weekly opening hours for each location." />

      {locations.isLoading ? <Skeleton className="h-72 w-full rounded-2xl" /> : null}

      {locations.isError ? (
        <ErrorState
          message={locations.error instanceof ApiError ? locations.error.message : undefined}
          onRetry={() => void locations.refetch()}
        />
      ) : null}

      {locations.data && locations.data.length === 0 ? (
        <EmptyState icon={Clock} title="No locations" description="Add a location first, then set its opening hours." />
      ) : null}

      {selected ? (
        <div className="flex max-w-2xl flex-col gap-4">
          {(locations.data ?? []).length > 1 ? (
            <Select value={selected.id} onValueChange={setSelectedId}>
              <SelectTrigger className="data-[size=default]:h-11 w-full sm:w-72">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {(locations.data ?? []).map((location) => (
                  <SelectItem key={location.id} value={location.id}>
                    {location.name}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          ) : null}
          <HoursForm key={`${selected.id}-${JSON.stringify(selected.openingHours)}`} location={selected} canManage={canManage} />
        </div>
      ) : null}
    </div>
  );
}
