"use client";

import { useMemo, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2, Plus, Search, Tag } from "lucide-react";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { filterProductCategories } from "@/lib/product-categories/filter-product-categories";
import type { CategoryStatus } from "@/lib/categories/category-status";
import type { ProductCategory } from "@/lib/product-categories/product-category";
import { ApiError } from "@/types/api-error";
import { ProductCategoryDialog, PRODUCT_CATEGORIES_QUERY_KEY } from "./product-category-dialog";

type Dialogs = { kind: "closed" } | { kind: "create" } | { kind: "edit"; categoryId: string };

const ITEM_LABEL = "product category";

export function ProductCategoryManagement() {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<CategoryStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [dialog, setDialog] = useState<Dialogs>({ kind: "closed" });
  const [statusChange, setStatusChange] = useState<ProductCategory | null>(null);

  const categories = useQuery({
    queryKey: PRODUCT_CATEGORIES_QUERY_KEY,
    queryFn: () => clientFetch<ProductCategory[]>("/api/admin-product-categories"),
  });

  const sorted = useMemo(
    () => [...(categories.data ?? [])].sort((left, right) => left.displayOrder - right.displayOrder),
    [categories.data],
  );

  const visible = useMemo(
    () => filterProductCategories(sorted, { status: statusFilter, search }),
    [sorted, statusFilter, search],
  );
  const activeFilters = (statusFilter !== ALL_OPTIONS ? 1 : 0) + (search.trim() !== "" ? 1 : 0);

  const nextDisplayOrder = Math.max(0, ...sorted.map((category) => category.displayOrder)) + 1;
  const editing =
    dialog.kind === "edit" ? (categories.data ?? []).find((category) => category.id === dialog.categoryId) ?? null : null;

  const statusMutation = useMutation({
    mutationFn: (category: ProductCategory) =>
      clientFetch(`/api/admin-product-categories/${category.id}/${category.status === "ACTIVE" ? "deprecate" : "reactivate"}`, {
        method: "POST",
      }),
    onSuccess: async () => {
      toast.success("Status updated.");
      await queryClient.invalidateQueries({ queryKey: PRODUCT_CATEGORIES_QUERY_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the status."),
    onSettled: () => setStatusChange(null),
  });

  const canUpdate = can("CATEGORY_UPDATE");
  const canChangeStatus = can("CATEGORY_DEPRECATE");
  const showActions = canUpdate || canChangeStatus;
  const deprecating = statusChange?.status === "ACTIVE";

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Product categories"
        description="Menu categories vendors assign to their products, such as Starters or Beverages. Deprecated categories can no longer be chosen for new products."
        actions={
          can("CATEGORY_CREATE") ? (
            <Button onClick={() => setDialog({ kind: "create" })}>
              <Plus className="size-4" />
              New {ITEM_LABEL}
            </Button>
          ) : null
        }
      />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Name" label={`Search ${ITEM_LABEL}s`} />}
        activeCount={activeFilters}
        onClear={() => {
          setSearch("");
          setStatusFilter(ALL_OPTIONS);
        }}
        summary={categories.data ? `${visible.length} of ${categories.data.length} ${ITEM_LABEL}s` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="Any status"
          value={statusFilter}
          options={[
            { value: "ACTIVE", label: "Active" },
            { value: "DEPRECATED", label: "Deprecated" },
          ]}
          onChange={setStatusFilter}
        />
      </FilterBar>

      {categories.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
        </div>
      ) : null}

      {categories.isError ? (
        <ErrorState
          message={categories.error instanceof ApiError ? categories.error.message : undefined}
          onRetry={() => void categories.refetch()}
        />
      ) : null}

      {categories.data && categories.data.length === 0 ? (
        <EmptyState icon={Tag} title={`No ${ITEM_LABEL}s yet`} description={`Create the first ${ITEM_LABEL}.`} />
      ) : null}

      {categories.data && categories.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={Search} title="Nothing found" description="No entry matches the current filters." />
      ) : null}

      {visible.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Logo</TableHead>
                <TableHead>Name</TableHead>
                <TableHead>Position</TableHead>
                <TableHead>Status</TableHead>
                {showActions ? <TableHead className="text-right">Actions</TableHead> : null}
              </TableRow>
            </TableHeader>
            <TableBody>
              {visible.map((category) => (
                <TableRow key={category.id}>
                  <TableCell>
                    {category.logoUrl ? (
                      // eslint-disable-next-line @next/next/no-img-element
                      <img src={category.logoUrl} alt={`${category.name} logo`} className="size-10 rounded-lg border bg-card object-contain" />
                    ) : (
                      <Badge variant="destructive">Missing</Badge>
                    )}
                  </TableCell>
                  <TableCell className="font-medium">{category.name}</TableCell>
                  <TableCell className="text-muted-foreground">{category.displayOrder}</TableCell>
                  <TableCell>
                    <Badge variant={category.status === "ACTIVE" ? "default" : "secondary"}>
                      {category.status === "ACTIVE" ? "Active" : "Deprecated"}
                    </Badge>
                  </TableCell>
                  {showActions ? (
                    <TableCell>
                      <div className="flex justify-end gap-2">
                        {canUpdate ? (
                          <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "edit", categoryId: category.id })}>
                            Edit
                          </Button>
                        ) : null}
                        {canChangeStatus ? (
                          <Button size="sm" variant="outline" onClick={() => setStatusChange(category)}>
                            {category.status === "ACTIVE" ? "Deprecate" : "Reactivate"}
                          </Button>
                        ) : null}
                      </div>
                    </TableCell>
                  ) : null}
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {dialog.kind === "create" ? (
        <ProductCategoryDialog
          category={null}
          nextDisplayOrder={nextDisplayOrder}
          onClose={() => setDialog({ kind: "closed" })}
        />
      ) : null}
      {dialog.kind === "edit" && editing ? (
        <ProductCategoryDialog
          key={editing.id}
          category={editing}
          nextDisplayOrder={nextDisplayOrder}
          onClose={() => setDialog({ kind: "closed" })}
        />
      ) : null}

      <AlertDialog open={statusChange !== null} onOpenChange={(open) => !open && setStatusChange(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{deprecating ? `Deprecate this ${ITEM_LABEL}?` : `Reactivate this ${ITEM_LABEL}?`}</AlertDialogTitle>
            <AlertDialogDescription>
              {deprecating
                ? `"${statusChange?.name}" will no longer be offered to vendors. Existing records keep it.`
                : `"${statusChange?.name}" will be offered to vendors again.`}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={statusMutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={statusMutation.isPending}
              onClick={(event) => {
                event.preventDefault();
                if (statusChange) statusMutation.mutate(statusChange);
              }}
            >
              {statusMutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {deprecating ? "Deprecate" : "Reactivate"}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
