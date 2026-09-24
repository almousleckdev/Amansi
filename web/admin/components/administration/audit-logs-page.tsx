"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { ChevronLeft, ChevronRight, ScrollText } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import type { AuditLogPage } from "@/lib/administration/types";
import { ApiError } from "@/types/api";

const PAGE_SIZE = 25;
const MILLISECONDS_PER_DAY = 24 * 60 * 60 * 1000;

type Filters = { action: string; resourceType: string; result: string; from: string; to: string };

const NO_FILTERS: Filters = { action: "", resourceType: "", result: "", from: "", to: "" };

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
  const [draft, setDraft] = useState<Filters>(NO_FILTERS);
  const [applied, setApplied] = useState<Filters>(NO_FILTERS);
  const [page, setPage] = useState(0);

  const logs = useQuery({
    queryKey: ["administration", "audit-logs", applied, page],
    queryFn: () => clientFetch<AuditLogPage>(`/api/audit-logs?${toQueryString(applied, page)}`),
    placeholderData: keepPreviousData,
  });

  const totalPages = logs.data ? Math.max(1, Math.ceil(logs.data.total / PAGE_SIZE)) : 1;
  const hasFilters = Object.values(applied).some((value) => value !== "");

  function applyFilters(event: React.FormEvent) {
    event.preventDefault();
    setApplied(draft);
    setPage(0);
  }

  function clearFilters() {
    setDraft(NO_FILTERS);
    setApplied(NO_FILTERS);
    setPage(0);
  }

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Audit logs</h1>
        <p className="text-sm text-muted-foreground">
          A permanent record of sensitive actions taken in the admin panel. Entries can be searched but never edited or removed.
        </p>
      </div>

      <form onSubmit={applyFilters} className="grid gap-3 rounded-lg border p-3 sm:grid-cols-2 lg:grid-cols-6">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="audit-action">Action</Label>
          <Input
            id="audit-action"
            placeholder="e.g. ROLE_CREATED"
            value={draft.action}
            onChange={(event) => setDraft({ ...draft, action: event.target.value })}
          />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="audit-resource">Resource</Label>
          <Input
            id="audit-resource"
            placeholder="e.g. Role"
            value={draft.resourceType}
            onChange={(event) => setDraft({ ...draft, resourceType: event.target.value })}
          />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="audit-result">Result</Label>
          <select
            id="audit-result"
            value={draft.result}
            onChange={(event) => setDraft({ ...draft, result: event.target.value })}
            className="h-9 rounded-lg border border-input bg-transparent px-2 text-sm"
          >
            <option value="">Any</option>
            <option value="SUCCESS">Success</option>
            <option value="FAILURE">Failure</option>
          </select>
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="audit-from">From</Label>
          <Input id="audit-from" type="date" value={draft.from} onChange={(event) => setDraft({ ...draft, from: event.target.value })} />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="audit-to">To</Label>
          <Input id="audit-to" type="date" value={draft.to} onChange={(event) => setDraft({ ...draft, to: event.target.value })} />
        </div>
        <div className="flex items-end gap-2">
          <Button type="submit">Apply</Button>
          {hasFilters ? (
            <Button type="button" variant="outline" onClick={clearFilters}>
              Clear
            </Button>
          ) : null}
        </div>
      </form>

      {logs.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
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
        <div className="rounded-lg border">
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
                  <TableCell>{entry.actorUsername ?? <span className="text-muted-foreground">Unknown</span>}</TableCell>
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
        <div className="flex items-center justify-between text-sm text-muted-foreground">
          <span>
            Page {page + 1} of {totalPages} · {logs.data.total} entries
          </span>
          <div className="flex gap-2">
            <Button size="sm" variant="outline" disabled={page === 0} onClick={() => setPage((current) => current - 1)}>
              <ChevronLeft className="size-4" />
              Previous
            </Button>
            <Button size="sm" variant="outline" disabled={page + 1 >= totalPages} onClick={() => setPage((current) => current + 1)}>
              Next
              <ChevronRight className="size-4" />
            </Button>
          </div>
        </div>
      ) : null}
    </div>
  );
}
