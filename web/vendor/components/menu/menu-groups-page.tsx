"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Boxes, Plus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { useAuth } from "@/components/providers/auth-provider";
import { ErrorState } from "@/components/feedback/error-state";
import { MenuGroupDialog } from "@/components/menu/menu-group-dialog";
import { MenuGroupProductsDialog } from "@/components/menu/menu-group-products-dialog";
import { MENU_GROUPS_KEY, fetchMenuGroups } from "@/lib/menu/queries";
import type { MenuGroup } from "@/lib/menu/types";
import { ApiError } from "@/types/api";

type Dialogs =
  | { kind: "closed" }
  | { kind: "create" }
  | { kind: "edit"; groupId: string }
  | { kind: "products"; groupId: string };

export function MenuGroupsPage() {
  const canUpdate = useAuth().can("MENU_UPDATE");
  const [dialog, setDialog] = useState<Dialogs>({ kind: "closed" });
  const groups = useQuery({ queryKey: MENU_GROUPS_KEY, queryFn: fetchMenuGroups });

  const sorted = [...(groups.data ?? [])].sort((left, right) => left.displayOrder - right.displayOrder);
  const nextDisplayOrder = Math.max(-1, ...sorted.map((group) => group.displayOrder)) + 1;
  const selected: MenuGroup | null =
    dialog.kind === "edit" || dialog.kind === "products"
      ? (groups.data ?? []).find((group) => group.id === dialog.groupId) ?? null
      : null;

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Menu groups</h1>
          <p className="text-sm text-muted-foreground">
            Sections of your menu that customers browse, such as Breakfast, Lunch or Drinks. Each group holds the products shown
            in that section.
          </p>
        </div>
        {canUpdate ? (
          <Button onClick={() => setDialog({ kind: "create" })}>
            <Plus className="size-4" />
            New menu group
          </Button>
        ) : null}
      </div>

      {groups.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-16 w-full" />
          <Skeleton className="h-16 w-full" />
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

      <ul className="flex flex-col gap-2">
        {sorted.map((group) => (
          <li key={group.id} className="flex items-center justify-between gap-3 rounded-lg border p-4">
            <div>
              <p className="font-medium">{group.name}</p>
              <p className="text-sm text-muted-foreground">
                {group.productIds.length} product(s) · position {group.displayOrder}
              </p>
            </div>
            {canUpdate ? (
              <div className="flex gap-2">
                <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "products", groupId: group.id })}>
                  Products
                </Button>
                <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "edit", groupId: group.id })}>
                  Edit
                </Button>
              </div>
            ) : null}
          </li>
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
