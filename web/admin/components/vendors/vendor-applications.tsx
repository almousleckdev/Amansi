"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Store } from "lucide-react";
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
import { activeVendorFilterCount, filterVendors, vendorStatusCounts } from "@/lib/vendors/filter";
import { BUSINESS_TYPE_LABELS, STATUS_LABELS } from "@/lib/vendors/presentation";
import type { BusinessStatus } from "@/lib/vendors/business-status";
import type { VendorApplicationSummary } from "@/lib/vendors/vendor-application-summary";
import { ApiError } from "@/types/api-error";
import { VendorDetailSheet } from "./vendor-detail-sheet";


const STATUS_ORDER: BusinessStatus[] = ["PENDING_REVIEW", "REJECTED", "ACTIVE", "SUSPENDED", "DEACTIVATED", "DELETED"];

export function VendorApplications() {
  const [status, setStatus] = useState<BusinessStatus | typeof ALL_OPTIONS>("PENDING_REVIEW");
  const [businessType, setBusinessType] = useState<string>(ALL_OPTIONS);
  const [submitted, setSubmitted] = useState(EMPTY_DATE_RANGE);
  const [search, setSearch] = useState("");
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const includeDeleted = status === "DELETED";

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["vendor-applications", includeDeleted],
    queryFn: () => clientFetch<VendorApplicationSummary[]>(`/api/vendors?includeDeleted=${includeDeleted}`),
  });

  const filters = useMemo(() => ({ status, businessType, submitted, search }), [status, businessType, submitted, search]);
  const visible = useMemo(() => filterVendors(data ?? [], filters), [data, filters]);
  const counts = useMemo(() => vendorStatusCounts(data ?? []), [data]);
  const activeCount = activeVendorFilterCount(filters);

  function clearFilters() {
    setStatus(ALL_OPTIONS);
    setBusinessType(ALL_OPTIONS);
    setSubmitted(EMPTY_DATE_RANGE);
    setSearch("");
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Vendors" description="Review vendor applications and manage their status." />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Business or legal name" label="Search vendors" />}
        activeCount={activeCount}
        onClear={clearFilters}
        summary={data ? `${visible.length} of ${data.length} vendors` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="All statuses"
          allCount={counts.ALL}
          value={status}
          options={STATUS_ORDER.map((value) => ({ value, label: STATUS_LABELS[value], count: counts[value] ?? 0 }))}
          onChange={setStatus}
        />
        <FilterSelect
          label="Business type"
          allLabel="All types"
          value={businessType}
          options={Object.entries(BUSINESS_TYPE_LABELS).map(([value, label]) => ({ value, label }))}
          onChange={setBusinessType}
        />
        <DateRangeFilter label="Submitted" value={submitted} onChange={setSubmitted} />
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
        <EmptyState icon={Store} title="No vendors found" description="Nothing matches the current filter." />
      ) : null}

      {visible.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Business</TableHead>
                <TableHead>Type</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Submitted</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {visible.map((item) => (
                <TableRow key={item.id} className="cursor-pointer" onClick={() => setSelectedId(item.id)}>
                  <TableCell>
                    <div className="font-medium">{item.displayName}</div>
                    <div className="text-xs text-muted-foreground">{item.legalName}</div>
                  </TableCell>
                  <TableCell>{BUSINESS_TYPE_LABELS[item.businessType] ?? item.businessType}</TableCell>
                  <TableCell>
                    <div className="flex items-center gap-2">
                      <Badge variant={item.status === "ACTIVE" ? "default" : "secondary"}>
                        {STATUS_LABELS[item.status]}
                      </Badge>
                      {item.resubmissionCount > 0 ? <Badge variant="outline">Resubmitted</Badge> : null}
                    </div>
                  </TableCell>
                  <TableCell className="text-right text-muted-foreground">
                    {new Date(item.submittedAt).toLocaleDateString()}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      <VendorDetailSheet businessId={selectedId} onClose={() => setSelectedId(null)} />
    </div>
  );
}
