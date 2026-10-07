import type { CategoryNode } from "@/lib/categories/category-node";
import type { CategoryTreeActions } from "./category-tree-actions";
import { CategoryRow } from "./category-row";

export function CategoryTreeBranch({
  nodes,
  depth,
  collapsed,
  forceExpanded,
  actions,
}: {
  nodes: CategoryNode[];
  depth: number;
  collapsed: ReadonlySet<string>;
  forceExpanded: boolean;
  actions: CategoryTreeActions;
}) {
  return (
    <>
      {nodes.map(({ category, children }) => {
        const expanded = forceExpanded || !collapsed.has(category.id);
        return (
          <div key={category.id} role="group">
            <CategoryRow
              category={category}
              depth={depth}
              expandable={children.length > 0}
              expanded={expanded}
              canMoveUp={actions.canMove(category, "up")}
              canMoveDown={actions.canMove(category, "down")}
              canCreate={actions.canCreate}
              canUpdate={actions.canUpdate}
              canChangeStatus={actions.canChangeStatus}
              onToggle={() => actions.onToggle(category)}
              onAddChild={() => actions.onAddChild(category)}
              onEdit={() => actions.onEdit(category)}
              onMove={(direction) => actions.onMove(category, direction)}
              onChangeStatus={() => actions.onChangeStatus(category)}
              onDelete={() => actions.onDelete(category)}
            />
            {expanded && children.length > 0 ? (
              <CategoryTreeBranch nodes={children} depth={depth + 1} collapsed={collapsed} forceExpanded={forceExpanded} actions={actions} />
            ) : null}
          </div>
        );
      })}
    </>
  );
}
