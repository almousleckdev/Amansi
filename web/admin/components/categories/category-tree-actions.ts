import type { ManagedCategory } from "@/lib/categories/managed-category";
import type { MoveDirection } from "@/lib/categories/move-among-siblings";

export type CategoryTreeActions = {
  canCreate: boolean;
  canUpdate: boolean;
  canChangeStatus: boolean;
  canMove: (category: ManagedCategory, direction: MoveDirection) => boolean;
  onToggle: (category: ManagedCategory) => void;
  onAddChild: (category: ManagedCategory) => void;
  onEdit: (category: ManagedCategory) => void;
  onMove: (category: ManagedCategory, direction: MoveDirection) => void;
  onChangeStatus: (category: ManagedCategory) => void;
  onDelete: (category: ManagedCategory) => void;
};
