"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Search, Store } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { StatusFilterChips } from "@/components/detail/status-filter-chips";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { BUSINESS_TYPE_LABELS, STATUS_LABELS } from "@/lib/vendors/presentation";
import type { BusinessStatus, VendorApplicationSummary } from "@/lib/vendors/types";
import { ApiError } from "@/types/api";
import { VendorDetailSheet } from "./vendor-detail-sheet";

const FILTERS: { value: BusinessStatus | "ALL"; label: string }[] = [
  { value: "ALL", label: "All" },
  { value: "PENDING_REVIEW", label: "Pending review" },
  { value: "REJECTED", label: "Rejected" },
  { value: "ACTIVE", label: "Active" },
  { value: "SUSPENDED", label: "Suspended" },
  { value: "DEACTIVATED", label: "Deactivated" },
  { value: "DELETED", label: "Deleted" },
];

export function VendorApplications() {
  const [filter, setFilter] = useState<BusinessStatus | "ALL">("PENDING_REVIEW");
  const [search, setSearch] = useState("");
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const includeDeleted = filter === "DELETED";

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["vendor-applications", includeDeleted],
    queryFn: () => clientFetch<VendorApplicationSummary[]>(`/api/vendors?includeDeleted=${includeDeleted}`),
  });

  const visible = useMemo(() => {
    const term = search.trim().toLowerCase();
    return (data ?? []).filter(
      (item) =>
        (filter === "ALL" || item.status === filter) &&
        (term === "" ||
          item.displayName.toLowerCase().includes(term) ||
          item.legalName.toLowerCase().includes(term)),
    );
  }, [data, filter, search]);

  const counts = useMemo(() => {
    const result: Record<string, number> = { ALL: data?.length ?? 0 };
    for (const item of data ?? []) result[item.status] = (result[item.status] ?? 0) + 1;
    return result;
  }, [data]);

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Vendors</h1>
        <p className="text-sm text-muted-foreground">Review vendor applications and manage their status.</p>
      </div>

      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <StatusFilterChips options={FILTERS} selected={filter} counts={counts} onSelect={setFilter} />
        <div className="relative w-full sm:w-72">
          <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="Search by business name"
            className="pl-8"
          />
        </div>
      </div>

      {isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
        </div>
      ) : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && visible.length === 0 ? (
        <EmptyState icon={Store} title="No vendors found" description="Nothing matches the current filter." />
      ) : null}

      {visible.length > 0 ? (
        <div className="rounded-lg border">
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
                    <Badge variant={item.status === "ACTIVE" ? "default" : "secondary"}>
                      {STATUS_LABELS[item.status]}
                    </Badge>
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
