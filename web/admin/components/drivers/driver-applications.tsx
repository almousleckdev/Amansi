"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Car } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { DateRangeFilter } from "@/components/filters/date-range-filter";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { EMPTY_DATE_RANGE } from "@/lib/filters/date-range";
import { activeDriverFilterCount, driverCities, driverStatusCounts, filterDrivers } from "@/lib/drivers/filter";
import { type ApplicationState } from "@/lib/drivers/application-state";
import { DRIVER_STATUS_LABELS } from "@/lib/drivers/presentation";
import type { DriverAccountStatus } from "@/lib/drivers/driver-account-status";
import type { DriverApplicationSummary } from "@/lib/drivers/driver-application-summary";
import { ApiError } from "@/types/api-error";
import { DriverDetailSheet } from "./driver-detail-sheet";


const STATUS_ORDER: DriverAccountStatus[] = [
  "PENDING_APPROVAL",
  "APPROVED",
  "SUSPENDED",
  "REJECTED",
  "DEACTIVATED",
  "DELETED",
];

export function DriverApplications() {
  const [status, setStatus] = useState<DriverAccountStatus | typeof ALL_OPTIONS>("PENDING_APPROVAL");
  const [application, setApplication] = useState<ApplicationState | "ALL">("ALL");
  const [city, setCity] = useState<string>(ALL_OPTIONS);
  const [registered, setRegistered] = useState(EMPTY_DATE_RANGE);
  const [search, setSearch] = useState("");
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["driver-applications"],
    queryFn: () => clientFetch<DriverApplicationSummary[]>("/api/drivers"),
  });

  const filters = useMemo(
    () => ({ status, application, city, registered, search }),
    [status, application, city, registered, search],
  );
  const visible = useMemo(() => filterDrivers(data ?? [], filters), [data, filters]);
  const counts = useMemo(() => driverStatusCounts(data ?? []), [data]);
  const cities = useMemo(() => driverCities(data ?? []), [data]);
  const activeCount = activeDriverFilterCount(filters);

  function clearFilters() {
    setStatus(ALL_OPTIONS);
    setApplication("ALL");
    setCity(ALL_OPTIONS);
    setRegistered(EMPTY_DATE_RANGE);
    setSearch("");
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Drivers" description="Review driver applications and manage their status." />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Name or phone number" label="Search drivers" />}
        activeCount={activeCount}
        onClear={clearFilters}
        summary={data ? `${visible.length} drivers shown` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="All statuses"
          allCount={counts.ALL}
          value={status}
          options={STATUS_ORDER.map((value) => ({ value, label: DRIVER_STATUS_LABELS[value], count: counts[value] ?? 0 }))}
          onChange={setStatus}
        />
        <FilterSelect
          label="Application"
          allLabel="Any application"
          value={application}
          options={[
            { value: "SUBMITTED", label: "Submitted" },
            { value: "INCOMPLETE", label: "Incomplete" },
          ]}
          onChange={setApplication}
        />
        <FilterSelect
          label="City"
          allLabel="All cities"
          value={city}
          options={cities.map((value) => ({ value, label: value }))}
          onChange={setCity}
        />
        <DateRangeFilter label="Registered" value={registered} onChange={setRegistered} />
      </FilterBar>

      {isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
        </div>
      ) : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && visible.length === 0 ? (
        <EmptyState icon={Car} title="No drivers found" description="Nothing matches the current filter." />
      ) : null}

      {visible.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Driver</TableHead>
                <TableHead>City</TableHead>
                <TableHead>Application</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Registered</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {visible.map((item) => (
                <TableRow key={item.id} className="cursor-pointer" onClick={() => setSelectedId(item.id)}>
                  <TableCell>
                    <div className="font-medium">{item.fullName ?? "Name not provided"}</div>
                    <div className="text-xs text-muted-foreground">{item.phoneNumber}</div>
                  </TableCell>
                  <TableCell>{item.city ?? "—"}</TableCell>
                  <TableCell className="text-muted-foreground">{item.submitted ? "Submitted" : "Incomplete"}</TableCell>
                  <TableCell>
                    <div className="flex items-center gap-2">
                      <Badge variant={item.status === "APPROVED" ? "default" : "secondary"}>
                        {DRIVER_STATUS_LABELS[item.status]}
                      </Badge>
                      {item.resubmissionCount > 0 ? <Badge variant="outline">Resubmitted</Badge> : null}
                    </div>
                  </TableCell>
                  <TableCell className="text-right text-muted-foreground">
                    {new Date(item.createdAt).toLocaleDateString()}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      <DriverDetailSheet driverId={selectedId} onClose={() => setSelectedId(null)} />
    </div>
  );
}
