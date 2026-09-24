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
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import type { CategoryKind, ManagedCategory } from "@/lib/categories/types";
import { ApiError } from "@/types/api";
import { CategoryDialog, categoriesQueryKey } from "./category-dialog";

type Dialogs = { kind: "closed" } | { kind: "create" } | { kind: "edit"; categoryId: string };

export function CategoryManagement({
  kind,
  title,
  description,
  itemLabel,
}: {
  kind: CategoryKind;
  title: string;
  description: string;
  itemLabel: string;
}) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [search, setSearch] = useState("");
  const [dialog, setDialog] = useState<Dialogs>({ kind: "closed" });
  const [statusChange, setStatusChange] = useState<ManagedCategory | null>(null);

  const categories = useQuery({
    queryKey: categoriesQueryKey(kind),
    queryFn: () => clientFetch<ManagedCategory[]>(`/api/admin-categories?kind=${kind}`),
  });

  const sorted = useMemo(
    () => [...(categories.data ?? [])].sort((left, right) => left.displayOrder - right.displayOrder),
    [categories.data],
  );

  const visible = useMemo(() => {
    const term = search.trim().toLowerCase();
    return sorted.filter((category) => term === "" || category.name.toLowerCase().includes(term));
  }, [sorted, search]);

  const nextDisplayOrder = Math.max(0, ...sorted.map((category) => category.displayOrder)) + 1;
  const editing =
    dialog.kind === "edit" ? (categories.data ?? []).find((category) => category.id === dialog.categoryId) ?? null : null;

  const statusMutation = useMutation({
    mutationFn: (category: ManagedCategory) =>
      clientFetch(`/api/admin-categories/${category.id}/${category.status === "ACTIVE" ? "deprecate" : "reactivate"}`, {
        method: "POST",
      }),
    onSuccess: async () => {
      toast.success("Status updated.");
      await queryClient.invalidateQueries({ queryKey: categoriesQueryKey(kind) });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the status."),
    onSettled: () => setStatusChange(null),
  });

  const canUpdate = can("CATEGORY_UPDATE");
  const canChangeStatus = can("CATEGORY_DEPRECATE");
  const showActions = canUpdate || canChangeStatus;
  const deprecating = statusChange?.status === "ACTIVE";

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">{title}</h1>
          <p className="text-sm text-muted-foreground">{description}</p>
        </div>
        {can("CATEGORY_CREATE") ? (
          <Button onClick={() => setDialog({ kind: "create" })}>
            <Plus className="size-4" />
            New {itemLabel}
          </Button>
        ) : null}
      </div>

      <div className="relative w-full sm:w-72">
        <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
        <Input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search by name" className="pl-8" />
      </div>

      {categories.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
        </div>
      ) : null}

      {categories.isError ? (
        <ErrorState
          message={categories.error instanceof ApiError ? categories.error.message : undefined}
          onRetry={() => void categories.refetch()}
        />
      ) : null}

      {categories.data && categories.data.length === 0 ? (
        <EmptyState icon={Tag} title={`No ${itemLabel}s yet`} description={`Create the first ${itemLabel}.`} />
      ) : null}

      {categories.data && categories.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={Search} title="Nothing found" description="No entry matches your search." />
      ) : null}

      {visible.length > 0 ? (
        <div className="rounded-lg border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Name</TableHead>
                <TableHead>Position</TableHead>
                <TableHead>Status</TableHead>
                {showActions ? <TableHead className="text-right">Actions</TableHead> : null}
              </TableRow>
            </TableHeader>
            <TableBody>
              {visible.map((category) => (
                <TableRow key={category.id}>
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
        <CategoryDialog
          kind={kind}
          itemLabel={itemLabel}
          category={null}
          nextDisplayOrder={nextDisplayOrder}
          onClose={() => setDialog({ kind: "closed" })}
        />
      ) : null}
      {dialog.kind === "edit" && editing ? (
        <CategoryDialog
          key={editing.id}
          kind={kind}
          itemLabel={itemLabel}
          category={editing}
          nextDisplayOrder={nextDisplayOrder}
          onClose={() => setDialog({ kind: "closed" })}
        />
      ) : null}

      <AlertDialog open={statusChange !== null} onOpenChange={(open) => !open && setStatusChange(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{deprecating ? `Deprecate this ${itemLabel}?` : `Reactivate this ${itemLabel}?`}</AlertDialogTitle>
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
