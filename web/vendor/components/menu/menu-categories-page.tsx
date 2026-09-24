"use client";

import { useQuery } from "@tanstack/react-query";
import { Tag } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { MENU_CATEGORIES_KEY, fetchMenuCategories } from "@/lib/menu/queries";
import { ApiError } from "@/types/api";

export function MenuCategoriesPage() {
  const categories = useQuery({ queryKey: MENU_CATEGORIES_KEY, queryFn: fetchMenuCategories });

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Categories</h1>
        <p className="text-sm text-muted-foreground">
          Platform categories you can assign to your products. They are managed by Amansi. To organise your own menu, use
          menu groups.
        </p>
      </div>

      {categories.isLoading ? <Skeleton className="h-40 w-full" /> : null}

      {categories.isError ? (
        <ErrorState
          message={categories.error instanceof ApiError ? categories.error.message : undefined}
          onRetry={() => void categories.refetch()}
        />
      ) : null}

      {categories.data && categories.data.length === 0 ? (
        <EmptyState icon={Tag} title="No categories yet" description="Amansi has not published any categories." />
      ) : null}

      <ul className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
        {(categories.data ?? []).map((category) => (
          <li key={category.id} className="rounded-lg border px-4 py-3 text-sm font-medium">
            {category.name}
          </li>
        ))}
      </ul>
    </div>
  );
}
