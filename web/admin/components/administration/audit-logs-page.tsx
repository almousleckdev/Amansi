"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { ScrollText } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { DateRangeFilter } from "@/components/filters/date-range-filter";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { EMPTY_DATE_RANGE, isDateRangeActive, isDateRangeValid } from "@/lib/filters/date-range";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import type { AuditLogPage } from "@/lib/administration/audit-log-page";
import { ApiError } from "@/types/api-error";

const PAGE_SIZE = 25;
const SYSTEM_ACTOR_ID = "00000000-0000-0000-0000-000000000000";
const MILLISECONDS_PER_DAY = 24 * 60 * 60 * 1000;

type Filters = { action: string; resourceType: string; result: string; from: string; to: string };

function toQueryString(filters: Filters, page: number): string {
  const query = new URLSearchParams({ page: String(page), size: String(PAGE_SIZE) });
  if (filters.action.trim()) query.set("action", filters.action.trim());
  if (filters.resourceType.trim()) query.set("resourceType", filters.resourceType.trim());
  if (filters.result) query.set("result", filters.result);
  if (filters.from) query.set("from", new Date(`${filters.from}T00:00:00Z`).toISOString());
  if (filters.to) query.set("to", new Date(new Date(`${filters.to}T00:00:00Z`).getTime() + MILLISECONDS_PER_DAY).toISOString());
  return query.toString();
}

export function AuditLogsPage() {
  const [action, setAction] = useState("");
  const [resourceType, setResourceType] = useState("");
  const [result, setResult] = useState<string>(ALL_OPTIONS);
  const [range, setRange] = useState(EMPTY_DATE_RANGE);
  const [page, setPage] = useState(0);
  const debouncedAction = useDebouncedValue(action);
  const debouncedResource = useDebouncedValue(resourceType);

  const applied: Filters = {
    action: debouncedAction,
    resourceType: debouncedResource,
    result: result === ALL_OPTIONS ? "" : result,
    from: range.from,
    to: range.to,
  };

  const logs = useQuery({
    queryKey: ["administration", "audit-logs", applied, page],
    queryFn: () => clientFetch<AuditLogPage>(`/api/audit-logs?${toQueryString(applied, page)}`),
    placeholderData: keepPreviousData,
    enabled: isDateRangeValid(range),
  });

  const activeCount =
    (action.trim() !== "" ? 1 : 0) +
    (resourceType.trim() !== "" ? 1 : 0) +
    (result !== ALL_OPTIONS ? 1 : 0) +
    (isDateRangeActive(range) ? 1 : 0);
  const hasFilters = activeCount > 0;

  function clearFilters() {
    setAction("");
    setResourceType("");
    setResult(ALL_OPTIONS);
    setRange(EMPTY_DATE_RANGE);
    setPage(0);
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Audit logs"
        description="A permanent record of sensitive actions taken in the admin panel. Entries can be searched but never edited or removed."
      />

      <FilterBar
        search={
          <SearchField
            value={action}
            onChange={(value) => {
              setAction(value);
              setPage(0);
            }}
            placeholder="Action, e.g. ROLE_CREATED"
            label="Search by action"
          />
        }
        activeCount={activeCount}
        onClear={clearFilters}
        summary={logs.data ? `${logs.data.total} entries` : undefined}
      >
        <SearchField
          value={resourceType}
          onChange={(value) => {
            setResourceType(value);
            setPage(0);
          }}
          placeholder="Resource, e.g. Role"
          label="Search by resource"
        />
        <FilterSelect
          label="Result"
          allLabel="Any result"
          value={result}
          options={[
            { value: "SUCCESS", label: "Success" },
            { value: "FAILURE", label: "Failure" },
          ]}
          onChange={(value) => {
            setResult(value);
            setPage(0);
          }}
        />
        <DateRangeFilter
          label="When"
          value={range}
          onChange={(value) => {
            setRange(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {logs.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
        </div>
      ) : null}

      {logs.isError ? (
        <ErrorState
          message={logs.error instanceof ApiError ? logs.error.message : undefined}
          onRetry={() => void logs.refetch()}
        />
      ) : null}

      {logs.data && logs.data.entries.length === 0 ? (
        <EmptyState
          icon={ScrollText}
          title={hasFilters ? "Nothing found" : "No audit entries yet"}
          description={hasFilters ? "No entry matches these filters." : "Sensitive actions will be recorded here."}
        />
      ) : null}

      {logs.data && logs.data.entries.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>When</TableHead>
                <TableHead>Who</TableHead>
                <TableHead>Action</TableHead>
                <TableHead>Resource</TableHead>
                <TableHead>Result</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {logs.data.entries.map((entry) => (
                <TableRow key={entry.id}>
                  <TableCell className="whitespace-nowrap text-muted-foreground">
                    {new Date(entry.occurredAt).toLocaleString()}
                  </TableCell>
                  <TableCell>
                    {entry.actorUsername ?? (
                      <span className="text-muted-foreground">{entry.actorId === SYSTEM_ACTOR_ID ? "System" : "Unknown"}</span>
                    )}
                  </TableCell>
                  <TableCell className="font-mono text-xs">{entry.action}</TableCell>
                  <TableCell>
                    <div>{entry.resourceType}</div>
                    {entry.resourceId ? <div className="max-w-48 truncate font-mono text-xs text-muted-foreground">{entry.resourceId}</div> : null}
                  </TableCell>
                  <TableCell>
                    <Badge variant={entry.result === "SUCCESS" ? "default" : "secondary"}>
                      {entry.result === "SUCCESS" ? "Success" : "Failure"}
                    </Badge>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {logs.data && logs.data.total > PAGE_SIZE ? (
        <PaginationBar page={page} size={PAGE_SIZE} total={logs.data.total} onPageChange={setPage} />
      ) : null}
    </div>
  );
}
