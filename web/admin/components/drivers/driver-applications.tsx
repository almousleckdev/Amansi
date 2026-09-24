"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Car, Search } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { DRIVER_STATUS_LABELS } from "@/lib/drivers/presentation";
import type { DriverAccountStatus, DriverApplicationSummary } from "@/lib/drivers/types";
import { cn } from "@/lib/utils";
import { ApiError } from "@/types/api";
import { DriverDetailSheet } from "./driver-detail-sheet";

const FILTERS: { value: DriverAccountStatus | "ALL"; label: string }[] = [
  { value: "ALL", label: "All" },
  { value: "PENDING_APPROVAL", label: "Pending approval" },
  { value: "APPROVED", label: "Approved" },
  { value: "SUSPENDED", label: "Suspended" },
  { value: "REJECTED", label: "Rejected" },
];

export function DriverApplications() {
  const [filter, setFilter] = useState<DriverAccountStatus | "ALL">("PENDING_APPROVAL");
  const [search, setSearch] = useState("");
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["driver-applications"],
    queryFn: () => clientFetch<DriverApplicationSummary[]>("/api/drivers"),
  });

  const visible = useMemo(() => {
    const term = search.trim().toLowerCase();
    return (data ?? []).filter(
      (item) =>
        (filter === "ALL" || item.status === filter) &&
        (term === "" ||
          item.phoneNumber.includes(term) ||
          (item.fullName ?? "").toLowerCase().includes(term)),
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
        <h1 className="text-xl font-semibold tracking-tight">Drivers</h1>
        <p className="text-sm text-muted-foreground">Review driver applications and manage their status.</p>
      </div>

      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="flex flex-wrap gap-1.5">
          {FILTERS.map((option) => (
            <button
              key={option.value}
              type="button"
              onClick={() => setFilter(option.value)}
              className={cn(
                "rounded-full border px-3 py-1 text-sm transition-colors",
                filter === option.value
                  ? "border-primary bg-primary text-primary-foreground"
                  : "text-muted-foreground hover:bg-muted",
              )}
            >
              {option.label} <span className="opacity-70">{counts[option.value] ?? 0}</span>
            </button>
          ))}
        </div>
        <div className="relative w-full sm:w-72">
          <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="Search by name or phone"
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
        <EmptyState icon={Car} title="No drivers found" description="Nothing matches the current filter." />
      ) : null}

      {visible.length > 0 ? (
        <div className="rounded-lg border">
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
                    <Badge variant={item.status === "APPROVED" ? "default" : "secondary"}>
                      {DRIVER_STATUS_LABELS[item.status]}
                    </Badge>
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
