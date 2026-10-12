"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Users } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { CUSTOMERS_PAGE_SIZE, CUSTOMER_STATUS_LABELS, SIGN_IN_METHOD_LABELS } from "@/lib/customers/presentation";
import type { CustomerAccountStatus } from "@/lib/customers/customer-account-status";
import type { CustomerListPage } from "@/lib/customers/customer-list-page";
import type { CustomerSignInMethod } from "@/lib/customers/customer-sign-in-method";
import { ApiError } from "@/types/api-error";
import { CustomerDetailSheet } from "./customer-detail-sheet";

const STATUS_OPTIONS: { value: CustomerAccountStatus; label: string }[] = [
  { value: "ACTIVE", label: "Active" },
  { value: "BLOCKED", label: "Blocked" },
  { value: "DELETED", label: "Deleted" },
];

const SIGN_IN_OPTIONS: { value: CustomerSignInMethod; label: string }[] = [
  { value: "PHONE", label: "Phone" },
  { value: "GOOGLE", label: "Google" },
  { value: "APPLE", label: "Apple" },
];

export function CustomerList() {
  const [statusFilter, setStatusFilter] = useState<CustomerAccountStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [filter, setFilter] = useState<CustomerSignInMethod | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["customers", statusFilter, filter, debouncedSearch, page],
    queryFn: () => {
      const params = new URLSearchParams({ page: String(page), size: String(CUSTOMERS_PAGE_SIZE) });
      if (debouncedSearch.trim()) params.set("search", debouncedSearch.trim());
      if (filter !== ALL_OPTIONS) params.set("signInMethod", filter);
      if (statusFilter !== "ALL") params.set("status", statusFilter);
      return clientFetch<CustomerListPage>(`/api/customers?${params.toString()}`);
    },
    placeholderData: keepPreviousData,
  });

  const activeCount = (statusFilter !== ALL_OPTIONS ? 1 : 0) + (filter !== ALL_OPTIONS ? 1 : 0) + (search.trim() !== "" ? 1 : 0);

  function clearFilters() {
    setStatusFilter(ALL_OPTIONS);
    setFilter(ALL_OPTIONS);
    setSearch("");
    setPage(0);
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Customers" description="Customer accounts registered on the Naddina app." />

      <FilterBar
        search={
          <SearchField
            value={search}
            onChange={(value) => {
              setSearch(value);
              setPage(0);
            }}
            placeholder="Phone number"
            label="Search customers"
          />
        }
        activeCount={activeCount}
        onClear={clearFilters}
        summary={data ? `${data.total} customers` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="All statuses"
          value={statusFilter}
          options={STATUS_OPTIONS}
          onChange={(value) => {
            setStatusFilter(value);
            setPage(0);
          }}
        />
        <FilterSelect
          label="Sign-in method"
          allLabel="Any sign-in"
          value={filter}
          options={SIGN_IN_OPTIONS}
          onChange={(value) => {
            setFilter(value);
            setPage(0);
          }}
        />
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

      {data && data.items.length === 0 ? (
        <EmptyState icon={Users} title="No customers found" description="Nothing matches the current search and filter." />
      ) : null}

      {data && data.items.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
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
        <PaginationBar page={page} size={data.size} total={data.total} onPageChange={setPage} />
      ) : null}

      <CustomerDetailSheet customerId={selectedId} onClose={() => setSelectedId(null)} />
    </div>
  );
}
