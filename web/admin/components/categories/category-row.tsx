"use client";

import { ChevronDown, ChevronRight, ChevronUp, MoreHorizontal, Pencil, Plus, Power, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuSeparator, DropdownMenuTrigger } from "@/components/ui/dropdown-menu";
import type { ManagedCategory } from "@/lib/categories/managed-category";
import { cn } from "@/lib/utils";
import { CategoryStatusBadge } from "./category-status-badge";
import { CategoryThumbnail } from "./category-thumbnail";

type CategoryRowProps = {
  category: ManagedCategory;
  depth: number;
  expandable: boolean;
  expanded: boolean;
  canMoveUp: boolean;
  canMoveDown: boolean;
  canCreate: boolean;
  canUpdate: boolean;
  canChangeStatus: boolean;
  onToggle: () => void;
  onAddChild: () => void;
  onEdit: () => void;
  onMove: (direction: "up" | "down") => void;
  onChangeStatus: () => void;
  onDelete: () => void;
};

function usageLabel(category: ManagedCategory): string {
  const { directBusinessCount, totalBusinessCount } = category;
  const noun = totalBusinessCount === 1 ? "business" : "businesses";
  if (totalBusinessCount === directBusinessCount) return `${totalBusinessCount} ${noun}`;
  return `${totalBusinessCount} ${noun} (${directBusinessCount} direct)`;
}

export function CategoryRow(props: CategoryRowProps) {
  const { category, depth, expandable, expanded, canCreate, canUpdate, canChangeStatus } = props;
  const deletable = category.childCount === 0 && category.directBusinessCount === 0;
  const showMenu = canUpdate || canChangeStatus;

  return (
    <div
      role="treeitem"
      aria-level={depth + 1}
      aria-expanded={expandable ? expanded : undefined}
      aria-selected={false}
      className={cn("flex items-center gap-3 border-b px-3 py-2.5 last:border-b-0", category.status === "DEPRECATED" && "bg-muted/40")}
    >
      <div className="flex items-center gap-2" style={{ paddingLeft: `${depth * 28}px` }}>
        {depth > 0 ? <span aria-hidden className="text-muted-foreground">└─</span> : null}
        {expandable ? (
          <Button
            type="button"
            variant="ghost"
            size="icon"
            className="size-7"
            aria-label={expanded ? `Collapse ${category.name}` : `Expand ${category.name}`}
            onClick={props.onToggle}
          >
            {expanded ? <ChevronDown className="size-4" /> : <ChevronRight className="size-4" />}
          </Button>
        ) : (
          <span className="size-7" aria-hidden />
        )}
        <CategoryThumbnail url={category.iconUrl} name={category.name} />
      </div>

      <div className="min-w-0 flex-1">
        <div className="flex items-center gap-2">
          <span className={cn("truncate font-medium", category.status === "DEPRECATED" && "text-muted-foreground")}>{category.name}</span>
          <CategoryStatusBadge status={category.status} />
        </div>
        <p className="truncate text-xs text-muted-foreground">
          {category.slug}
          {category.childCount > 0 ? ` · ${category.childCount} subcategor${category.childCount === 1 ? "y" : "ies"}` : ""}
          {category.description ? ` · ${category.description}` : ""}
        </p>
      </div>

      <span className="hidden shrink-0 text-sm text-muted-foreground tabular-nums sm:block">{usageLabel(category)}</span>

      <div className="flex shrink-0 items-center gap-1">
        {canCreate ? (
          <Button type="button" size="sm" variant="outline" onClick={props.onAddChild} aria-label={`Add a subcategory to ${category.name}`}>
            <Plus className="size-4" />
            <span className="hidden md:inline">Subcategory</span>
          </Button>
        ) : null}
        {showMenu ? (
          <DropdownMenu>
            <DropdownMenuTrigger asChild>
              <Button type="button" size="icon" variant="ghost" className="size-8" aria-label={`Actions for ${category.name}`}>
                <MoreHorizontal className="size-4" />
              </Button>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end">
              {canUpdate ? (
                <>
                  <DropdownMenuItem onSelect={props.onEdit}>
                    <Pencil className="size-4" />
                    Edit
                  </DropdownMenuItem>
                  <DropdownMenuItem disabled={!props.canMoveUp} onSelect={() => props.onMove("up")}>
                    <ChevronUp className="size-4" />
                    Move up
                  </DropdownMenuItem>
                  <DropdownMenuItem disabled={!props.canMoveDown} onSelect={() => props.onMove("down")}>
                    <ChevronDown className="size-4" />
                    Move down
                  </DropdownMenuItem>
                </>
              ) : null}
              {canChangeStatus ? (
                <>
                  <DropdownMenuSeparator />
                  <DropdownMenuItem onSelect={props.onChangeStatus}>
                    <Power className="size-4" />
                    {category.status === "ACTIVE" ? "Deactivate" : "Activate"}
                  </DropdownMenuItem>
                  <DropdownMenuItem
                    disabled={!deletable}
                    variant="destructive"
                    onSelect={props.onDelete}
                    title={deletable ? undefined : "In use or has subcategories. Deactivate it instead."}
                  >
                    <Trash2 className="size-4" />
                    Delete
                  </DropdownMenuItem>
                </>
              ) : null}
            </DropdownMenuContent>
          </DropdownMenu>
        ) : null}
      </div>
    </div>
  );
}
