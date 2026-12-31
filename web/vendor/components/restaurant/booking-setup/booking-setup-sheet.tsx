"use client";

import { useQuery } from "@tanstack/react-query";
import { ErrorState } from "@/components/feedback/error-state";
import { BookingRulesForm } from "@/components/restaurant/booking-setup/booking-rules-form";
import { DiningTableList } from "@/components/restaurant/booking-setup/dining-table-list";
import { FirstTablesForm } from "@/components/restaurant/booking-setup/first-tables-form";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { bookingSettingsKey, diningTablesKey, fetchBookingSettings, fetchDiningTables } from "@/lib/restaurant/booking-setup";
import type { RestaurantLocation } from "@/lib/restaurant/restaurant-location";
import { ApiError } from "@/types/api-error";

type BookingSetupSheetProps = { location: Pick<RestaurantLocation, "id" | "name">; onClose: () => void };

export function BookingSetupSheet({ location, onClose }: BookingSetupSheetProps) {
  const settings = useQuery({
    queryKey: bookingSettingsKey(location.id),
    queryFn: () => fetchBookingSettings(location.id),
  });
  const tables = useQuery({ queryKey: diningTablesKey(location.id), queryFn: () => fetchDiningTables(location.id) });
  const error = settings.error ?? tables.error;

  return (
    <Sheet open onOpenChange={(next) => !next && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-xl">
        <SheetHeader>
          <SheetTitle>Tables and booking rules</SheetTitle>
          <SheetDescription>{location.name}</SheetDescription>
        </SheetHeader>
        <div className="flex flex-col gap-4 px-4 pb-6">
          {error ? (
            <ErrorState
              message={error instanceof ApiError ? error.message : undefined}
              onRetry={() => {
                void settings.refetch();
                void tables.refetch();
              }}
            />
          ) : settings.data && tables.data ? (
            <>
              {tables.data.length === 0 ? (
                <FirstTablesForm locationId={location.id} />
              ) : (
                <DiningTableList locationId={location.id} tables={tables.data} />
              )}
              <BookingRulesForm key={JSON.stringify(settings.data)} locationId={location.id} saved={settings.data} />
            </>
          ) : (
            <Skeleton className="h-64 w-full rounded-2xl" />
          )}
        </div>
      </SheetContent>
    </Sheet>
  );
}
