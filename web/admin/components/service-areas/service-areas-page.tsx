"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { MapPin } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { clientFetch } from "@/lib/api/client";
import {
  LOCATION_STATUS_LABELS,
  LOCATION_STATUS_OPTIONS,
  MIN_RADIUS_OPTIONS,
  SERVICE_AREAS_PAGE_SIZE,
  formatKilometres,
} from "@/lib/service-areas/presentation";
import { fetchServiceAreas } from "@/lib/service-areas/queries";
import type { LocationStatus } from "@/lib/service-areas/location-status";
import type { PricingRules } from "@/lib/settings/pricing-rules";
import { ApiError } from "@/types/api-error";

export function ServiceAreasPage() {
  const { can } = useAuth();
  const [status, setStatus] = useState<LocationStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [minRadius, setMinRadius] = useState<string>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);

  const query = { status, minRadius, search: debouncedSearch, page };
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["service-areas", query],
    queryFn: () => fetchServiceAreas(query),
    placeholderData: keepPreviousData,
  });
  const rules = useQuery({
    queryKey: ["pricing-rules"],
    queryFn: () => clientFetch<PricingRules>("/api/settings/pricing"),
    enabled: can("FINANCE_READ"),
    staleTime: 5 * 60_000,
  });
  const areas = data?.items ?? [];
  const activeCount = (status !== ALL_OPTIONS ? 1 : 0) + (minRadius !== ALL_OPTIONS ? 1 : 0) + (search.trim() !== "" ? 1 : 0);

  function reset<T>(setter: (value: T) => void) {
    return (value: T) => {
      setter(value);
      setPage(0);
    };
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Service areas"
        description={
          rules.data
            ? `Where each restaurant location delivers. Whatever its own radius, no order is delivered beyond ${formatKilometres(rules.data.maxDeliveryMetersExclusive)} by road.`
            : "Where each restaurant location delivers."
        }
      />

      <FilterBar
        search={<SearchField value={search} onChange={reset(setSearch)} placeholder="Restaurant, location or city" label="Search service areas" />}
        activeCount={activeCount}
        onClear={() => {
          setStatus(ALL_OPTIONS);
          setMinRadius(ALL_OPTIONS);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} locations` : undefined}
      >
        <FilterSelect label="Status" allLabel="Any status" value={status} options={LOCATION_STATUS_OPTIONS} onChange={reset(setStatus)} />
        <FilterSelect label="Radius" allLabel="Any radius" value={minRadius} options={MIN_RADIUS_OPTIONS} onChange={reset(setMinRadius)} />
      </FilterBar>

      {isLoading ? <Skeleton className="h-40 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && areas.length === 0 ? (
        <EmptyState icon={MapPin} title="No location found" description="Nothing matches the current filters." />
      ) : null}

      {areas.length > 0 ? (
        <div className="rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Restaurant</TableHead>
                <TableHead>Location</TableHead>
                <TableHead>City</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Delivery radius</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {areas.map((area) => (
                <TableRow key={area.locationId}>
                  <TableCell className="font-medium">{area.businessName}</TableCell>
                  <TableCell>
                    {area.locationName}
                    <span className="block text-xs text-muted-foreground">{area.address}</span>
                  </TableCell>
                  <TableCell>{area.city}</TableCell>
                  <TableCell>
                    <Badge variant={area.status === "OPEN" ? "default" : "secondary"}>{LOCATION_STATUS_LABELS[area.status]}</Badge>
                  </TableCell>
                  <TableCell className="text-right tabular-nums">{formatKilometres(area.deliveryRadiusMeters)}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {data && data.total > SERVICE_AREAS_PAGE_SIZE ? (
        <PaginationBar page={page} size={SERVICE_AREAS_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}
    </div>
  );
}
