"use client";

import { Loader2 } from "lucide-react";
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
import type { ManagedCategory } from "@/lib/categories/managed-category";

export function CategoryDeleteDialog({
  category,
  pending,
  onConfirm,
  onCancel,
}: {
  category: ManagedCategory | null;
  pending: boolean;
  onConfirm: (category: ManagedCategory) => void;
  onCancel: () => void;
}) {
  return (
    <AlertDialog open={category !== null} onOpenChange={(open) => !open && onCancel()}>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>Delete this category?</AlertDialogTitle>
          <AlertDialogDescription>
            &quot;{category?.name}&quot; will be permanently removed. This is only possible because no subcategory or business uses it. To
            retire a category that is in use, deactivate it instead.
          </AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel disabled={pending}>Cancel</AlertDialogCancel>
          <AlertDialogAction
            variant="destructive"
            disabled={pending}
            onClick={(event) => {
              event.preventDefault();
              if (category) onConfirm(category);
            }}
          >
            {pending ? <Loader2 className="animate-spin" /> : null}
            Delete
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}
