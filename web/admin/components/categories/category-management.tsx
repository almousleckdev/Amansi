"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Network, Plus, Search } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { buildCategoryTree } from "@/lib/categories/build-category-tree";
import type { CategoryNode } from "@/lib/categories/category-node";
import type { CategoryStatus } from "@/lib/categories/category-status";
import { countNodes, filterCategoryTree, isFiltering } from "@/lib/categories/filter-category-tree";
import type { ManagedCategory } from "@/lib/categories/managed-category";
import { moveAmongSiblings, type MoveDirection } from "@/lib/categories/move-among-siblings";
import { ApiError } from "@/types/api-error";
import { CategoryDeleteDialog } from "./category-delete-dialog";
import { CategoryFormDialog } from "./category-form-dialog";
import { CATEGORIES_QUERY_KEY } from "./category-query-key";
import { CategoryStatusDialog } from "./category-status-dialog";
import type { CategoryTreeActions } from "./category-tree-actions";
import { CategoryTreeBranch } from "./category-tree-branch";
import { useCategoryActions } from "./use-category-actions";

type FormTarget = { category: ManagedCategory | null; parentId: string | null };

function siblingsOf(tree: CategoryNode[], parentId: string | null): CategoryNode[] {
  if (parentId === null) return tree;
  const find = (nodes: CategoryNode[]): CategoryNode[] | null => {
    for (const node of nodes) {
      if (node.category.id === parentId) return node.children;
      const inner = find(node.children);
      if (inner) return inner;
    }
    return null;
  };
  return find(tree) ?? [];
}

export function CategoryManagement() {
  const { can } = useAuth();
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<CategoryStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [collapsed, setCollapsed] = useState<ReadonlySet<string>>(new Set());
  const [form, setForm] = useState<FormTarget | null>(null);
  const [statusTarget, setStatusTarget] = useState<ManagedCategory | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<ManagedCategory | null>(null);

  const categories = useQuery({
    queryKey: CATEGORIES_QUERY_KEY,
    queryFn: () => clientFetch<ManagedCategory[]>("/api/admin-categories"),
  });

  const { changeStatus, remove, reorder } = useCategoryActions(() => {
    setStatusTarget(null);
    setDeleteTarget(null);
  });

  const tree = useMemo(() => buildCategoryTree(categories.data ?? []), [categories.data]);
  const filters = useMemo(() => ({ status: statusFilter, search }), [statusFilter, search]);
  const visibleTree = useMemo(() => filterCategoryTree(tree, filters), [tree, filters]);
  const filtering = isFiltering(filters);
  const total = categories.data?.length ?? 0;

  const actions: CategoryTreeActions = {
    canCreate: can("CATEGORY_CREATE"),
    canUpdate: can("CATEGORY_UPDATE"),
    canChangeStatus: can("CATEGORY_DEPRECATE"),
    canMove: (category, direction) =>
      moveAmongSiblings(siblingsOf(tree, category.parentId), category.id, direction) !== null,
    onToggle: (category) =>
      setCollapsed((current) => {
        const next = new Set(current);
        if (!next.delete(category.id)) next.add(category.id);
        return next;
      }),
    onAddChild: (category) => setForm({ category: null, parentId: category.id }),
    onEdit: (category) => setForm({ category, parentId: category.parentId }),
    onMove: (category: ManagedCategory, direction: MoveDirection) => {
      const orderedIds = moveAmongSiblings(siblingsOf(tree, category.parentId), category.id, direction);
      if (orderedIds) reorder.mutate({ parentId: category.parentId, orderedIds });
    },
    onChangeStatus: setStatusTarget,
    onDelete: setDeleteTarget,
  };

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Categories"
        description="The platform taxonomy that classifies every business, such as Food & Dining or Groceries. Vendors can only choose from active categories; customers see the top-level ones."
        actions={
          actions.canCreate ? (
            <Button onClick={() => setForm({ category: null, parentId: null })}>
              <Plus className="size-4" />
              New category
            </Button>
          ) : null
        }
      />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Name, slug or description" label="Search categories" />}
        activeCount={(statusFilter !== ALL_OPTIONS ? 1 : 0) + (search.trim() !== "" ? 1 : 0)}
        onClear={() => {
          setSearch("");
          setStatusFilter(ALL_OPTIONS);
        }}
        summary={categories.data ? `${countNodes(visibleTree)} of ${total} categories` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="Any status"
          value={statusFilter}
          options={[
            { value: "ACTIVE", label: "Active" },
            { value: "DEPRECATED", label: "Inactive" },
          ]}
          onChange={setStatusFilter}
        />
      </FilterBar>

      {categories.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
        </div>
      ) : null}

      {categories.isError ? (
        <ErrorState
          message={categories.error instanceof ApiError ? categories.error.message : undefined}
          onRetry={() => void categories.refetch()}
        />
      ) : null}

      {categories.data && total === 0 ? (
        <EmptyState icon={Network} title="No categories yet" description="Create the first top-level category." />
      ) : null}

      {total > 0 && visibleTree.length === 0 ? (
        <EmptyState icon={Search} title="Nothing found" description="No category matches the current filters." />
      ) : null}

      {visibleTree.length > 0 ? (
        <div role="tree" aria-label="Category hierarchy" className="overflow-hidden rounded-2xl border bg-card">
          <CategoryTreeBranch nodes={visibleTree} depth={0} collapsed={collapsed} forceExpanded={filtering} actions={actions} />
        </div>
      ) : null}

      {form ? (
        <CategoryFormDialog
          key={form.category?.id ?? `new-${form.parentId ?? "root"}`}
          category={form.category}
          initialParentId={form.parentId}
          tree={tree}
          onClose={() => setForm(null)}
        />
      ) : null}

      <CategoryStatusDialog
        category={statusTarget}
        pending={changeStatus.isPending}
        onConfirm={(category) => changeStatus.mutate(category)}
        onCancel={() => setStatusTarget(null)}
      />
      <CategoryDeleteDialog
        category={deleteTarget}
        pending={remove.isPending}
        onConfirm={(category) => remove.mutate(category)}
        onCancel={() => setDeleteTarget(null)}
      />
    </div>
  );
}
