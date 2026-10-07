"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { clientFetch } from "@/lib/api/client";
import type { ManagedCategory } from "@/lib/categories/managed-category";
import { ApiError } from "@/types/api-error";
import { CATEGORIES_QUERY_KEY } from "./category-query-key";

function failureMessage(fallback: string) {
  return (error: unknown) => toast.error(error instanceof ApiError ? error.message : fallback);
}

export function useCategoryActions(onSettled: () => void) {
  const queryClient = useQueryClient();
  const refresh = () => queryClient.invalidateQueries({ queryKey: CATEGORIES_QUERY_KEY });

  const changeStatus = useMutation({
    mutationFn: (category: ManagedCategory) =>
      clientFetch(`/api/admin-categories/${category.id}/${category.status === "ACTIVE" ? "deprecate" : "reactivate"}`, {
        method: "POST",
      }),
    onSuccess: async () => {
      toast.success("Status updated.");
      await refresh();
    },
    onError: failureMessage("Could not update the status."),
    onSettled,
  });

  const remove = useMutation({
    mutationFn: (category: ManagedCategory) => clientFetch(`/api/admin-categories/${category.id}`, { method: "DELETE" }),
    onSuccess: async () => {
      toast.success("Category deleted.");
      await refresh();
    },
    onError: failureMessage("Could not delete the category."),
    onSettled,
  });

  const reorder = useMutation({
    mutationFn: (input: { parentId: string | null; orderedIds: string[] }) =>
      clientFetch("/api/admin-categories/order", { method: "PUT", body: input }),
    onSuccess: refresh,
    onError: failureMessage("Could not change the order."),
  });

  return { changeStatus, remove, reorder };
}
