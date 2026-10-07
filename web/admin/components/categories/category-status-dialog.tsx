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

export function CategoryStatusDialog({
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
  const deactivating = category?.status === "ACTIVE";
  const hasChildren = (category?.childCount ?? 0) > 0;

  return (
    <AlertDialog open={category !== null} onOpenChange={(open) => !open && onCancel()}>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>{deactivating ? "Deactivate this category?" : "Activate this category?"}</AlertDialogTitle>
          <AlertDialogDescription>
            {deactivating
              ? `"${category?.name}" ${hasChildren ? "and all of its subcategories will" : "will"} no longer be offered to vendors or shown to customers. Businesses already using ${hasChildren ? "them" : "it"} keep the link.`
              : `"${category?.name}" will be offered to vendors and shown to customers again. Its subcategories stay inactive until you activate them.`}
          </AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel disabled={pending}>Cancel</AlertDialogCancel>
          <AlertDialogAction
            disabled={pending}
            onClick={(event) => {
              event.preventDefault();
              if (category) onConfirm(category);
            }}
          >
            {pending ? <Loader2 className="animate-spin" /> : null}
            {deactivating ? "Deactivate" : "Activate"}
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}
