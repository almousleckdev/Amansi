"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Boxes, Plus } from "lucide-react";
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { useAuth } from "@/components/providers/auth-provider";
import { ErrorState } from "@/components/feedback/error-state";
import { MenuGroupCard } from "@/components/menu/menu-group-card";
import { MenuGroupDialog } from "@/components/menu/menu-group-dialog";
import { MenuGroupProductsDialog } from "@/components/menu/menu-group-products-dialog";
import { MENU_GROUPS_KEY, PRODUCTS_KEY, fetchMenuGroups, fetchProducts } from "@/lib/menu/queries";
import type { MenuGroup } from "@/lib/menu/menu-group";
import { ApiError } from "@/types/api-error";

type Dialogs =
  | { kind: "closed" }
  | { kind: "create" }
  | { kind: "edit"; groupId: string }
  | { kind: "products"; groupId: string };

export function MenuGroupsPage() {
  const canUpdate = useAuth().can("MENU_UPDATE");
  const [dialog, setDialog] = useState<Dialogs>({ kind: "closed" });
  const groups = useQuery({ queryKey: MENU_GROUPS_KEY, queryFn: fetchMenuGroups });
  const products = useQuery({ queryKey: PRODUCTS_KEY, queryFn: fetchProducts });

  const sorted = [...(groups.data ?? [])].sort((left, right) => left.displayOrder - right.displayOrder);
  const nextDisplayOrder = Math.max(-1, ...sorted.map((group) => group.displayOrder)) + 1;
  const selected: MenuGroup | null =
    dialog.kind === "edit" || dialog.kind === "products"
      ? (groups.data ?? []).find((group) => group.id === dialog.groupId) ?? null
      : null;

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Menu groups"
        description="Sections of your menu that customers browse, such as Breakfast, Lunch or Drinks. Each group holds the products shown in that section."
        actions={canUpdate ? (
          <Button onClick={() => setDialog({ kind: "create" })}>
            <Plus className="size-4" />
            New menu group
          </Button>
        ) : null}
      />

      {groups.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-32 w-full rounded-2xl" />
          <Skeleton className="h-32 w-full rounded-2xl" />
        </div>
      ) : null}

      {groups.isError ? (
        <ErrorState
          message={groups.error instanceof ApiError ? groups.error.message : undefined}
          onRetry={() => void groups.refetch()}
        />
      ) : null}

      {groups.data && groups.data.length === 0 ? (
        <EmptyState icon={Boxes} title="No menu groups" description="Create a group such as Breakfast or Drinks." />
      ) : null}

      <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        {sorted.map((group) => (
          <MenuGroupCard
            key={group.id}
            group={group}
            products={products.data ?? []}
            canUpdate={canUpdate}
            onProducts={(chosen) => setDialog({ kind: "products", groupId: chosen.id })}
            onEdit={(chosen) => setDialog({ kind: "edit", groupId: chosen.id })}
          />
        ))}
      </ul>

      {dialog.kind === "create" ? (
        <MenuGroupDialog group={null} nextDisplayOrder={nextDisplayOrder} onClose={() => setDialog({ kind: "closed" })} />
      ) : null}
      {dialog.kind === "edit" && selected ? (
        <MenuGroupDialog key={selected.id} group={selected} nextDisplayOrder={nextDisplayOrder} onClose={() => setDialog({ kind: "closed" })} />
      ) : null}
      {dialog.kind === "products" && selected ? (
        <MenuGroupProductsDialog group={selected} onClose={() => setDialog({ kind: "closed" })} />
      ) : null}
    </div>
  );
}
