"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { ChevronLeft, ChevronRight, Search, Users } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { StatusFilterChips, type StatusFilterOption } from "@/components/detail/status-filter-chips";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { CUSTOMERS_PAGE_SIZE, CUSTOMER_STATUS_LABELS, SIGN_IN_METHOD_LABELS } from "@/lib/customers/presentation";
import type { CustomerAccountStatus, CustomerListPage, CustomerSignInMethod } from "@/lib/customers/types";
import { ApiError } from "@/types/api";
import { CustomerDetailSheet } from "./customer-detail-sheet";

const STATUS_FILTERS: StatusFilterOption<CustomerAccountStatus>[] = [
  { value: "ALL", label: "All" },
  { value: "ACTIVE", label: "Active" },
  { value: "BLOCKED", label: "Blocked" },
  { value: "DELETED", label: "Deleted" },
];

const FILTERS: StatusFilterOption<CustomerSignInMethod>[] = [
  { value: "ALL", label: "Any sign-in" },
  { value: "PHONE", label: "Phone" },
  { value: "GOOGLE", label: "Google" },
  { value: "APPLE", label: "Apple" },
];

export function CustomerList() {
  const [statusFilter, setStatusFilter] = useState<CustomerAccountStatus | "ALL">("ALL");
  const [filter, setFilter] = useState<CustomerSignInMethod | "ALL">("ALL");
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["customers", statusFilter, filter, search, page],
    queryFn: () => {
      const params = new URLSearchParams({ page: String(page), size: String(CUSTOMERS_PAGE_SIZE) });
      if (search.trim()) params.set("search", search.trim());
      if (filter !== "ALL") params.set("signInMethod", filter);
      if (statusFilter !== "ALL") params.set("status", statusFilter);
      return clientFetch<CustomerListPage>(`/api/customers?${params.toString()}`);
    },
    placeholderData: keepPreviousData,
  });

  const totalPages = data ? Math.max(1, Math.ceil(data.total / data.size)) : 1;

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Customers</h1>
        <p className="text-sm text-muted-foreground">Customer accounts registered on the Amansi app.</p>
      </div>

      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="flex flex-col gap-2">
          <StatusFilterChips
            options={STATUS_FILTERS}
            selected={statusFilter}
            counts={{}}
            onSelect={(value) => {
              setStatusFilter(value);
              setPage(0);
            }}
          />
          <StatusFilterChips
            options={FILTERS}
            selected={filter}
            counts={{}}
            onSelect={(value) => {
              setFilter(value);
              setPage(0);
            }}
          />
        </div>
        <div className="relative w-full sm:w-72">
          <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            value={search}
            onChange={(event) => {
              setSearch(event.target.value);
              setPage(0);
            }}
            placeholder="Search by phone number"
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

      {data && data.items.length === 0 ? (
        <EmptyState icon={Users} title="No customers found" description="Nothing matches the current search and filter." />
      ) : null}

      {data && data.items.length > 0 ? (
        <div className="rounded-lg border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Phone</TableHead>
                <TableHead>Sign-in methods</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Registered</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.items.map((customer) => (
                <TableRow key={customer.id} className="cursor-pointer" onClick={() => setSelectedId(customer.id)}>
                  <TableCell className="font-medium">{customer.phoneNumber ?? "No phone number"}</TableCell>
                  <TableCell>
                    <div className="flex flex-wrap gap-1.5">
                      {customer.signInMethods.map((method) => (
                        <Badge key={method} variant="secondary">
                          {SIGN_IN_METHOD_LABELS[method]}
                        </Badge>
                      ))}
                    </div>
                  </TableCell>
                  <TableCell>
                    <Badge variant={customer.status === "ACTIVE" ? "default" : "secondary"}>
                      {CUSTOMER_STATUS_LABELS[customer.status]}
                    </Badge>
                  </TableCell>
                  <TableCell className="text-right text-muted-foreground">
                    {new Date(customer.registeredAt).toLocaleDateString()}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {data && data.total > data.size ? (
        <div className="flex items-center justify-between text-sm text-muted-foreground">
          <span>
            Page {page + 1} of {totalPages} · {data.total} customers
          </span>
          <div className="flex gap-2">
            <Button variant="outline" size="sm" disabled={page === 0} onClick={() => setPage((current) => current - 1)}>
              <ChevronLeft className="size-4" />
              Previous
            </Button>
            <Button variant="outline" size="sm" disabled={page + 1 >= totalPages} onClick={() => setPage((current) => current + 1)}>
              Next
              <ChevronRight className="size-4" />
            </Button>
          </div>
        </div>
      ) : null}

      <CustomerDetailSheet customerId={selectedId} onClose={() => setSelectedId(null)} />
    </div>
  );
}
