"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Plus, Tag } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { useAuth } from "@/components/providers/auth-provider";
import { ErrorState } from "@/components/feedback/error-state";
import { CategoryRequestDialog } from "@/components/menu/category-request-dialog";
import {
  CATEGORY_REQUESTS_KEY,
  MENU_CATEGORIES_KEY,
  fetchCategoryRequests,
  fetchMenuCategories,
} from "@/lib/menu/queries";
import type { CategoryRequestStatus } from "@/lib/menu/category-request-status";
import { ApiError } from "@/types/api-error";

const REQUEST_STATUS_LABELS: Record<CategoryRequestStatus, string> = {
  PENDING: "Pending review",
  APPROVED: "Approved",
  MERGED: "Merged into an existing category",
  REJECTED: "Not approved",
};

const KIND_LABELS = { PRODUCT: "Product category", BUSINESS: "Business category" } as const;

export function MenuCategoriesPage() {
  const canUpdate = useAuth().can("MENU_UPDATE");
  const [isRequesting, setIsRequesting] = useState(false);
  const categories = useQuery({ queryKey: MENU_CATEGORIES_KEY, queryFn: fetchMenuCategories });
  const requests = useQuery({ queryKey: CATEGORY_REQUESTS_KEY, queryFn: fetchCategoryRequests });

  return (
    <div className="flex flex-1 flex-col gap-6">
      <PageHeader
        title="Categories"
        description="Platform categories you can assign to your products. They are managed by Naddina. To organise your own menu, use menu groups."
        actions={canUpdate ? (
          <Button onClick={() => setIsRequesting(true)}>
            <Plus className="size-4" />
            Request a category
          </Button>
        ) : null}
      />

      {categories.isLoading ? <Skeleton className="h-24 w-full rounded-2xl" /> : null}

      {categories.isError ? (
        <ErrorState
          message={categories.error instanceof ApiError ? categories.error.message : undefined}
          onRetry={() => void categories.refetch()}
        />
      ) : null}

      {categories.data && categories.data.length === 0 ? (
        <EmptyState icon={Tag} title="No categories yet" description="Naddina has not published any categories." />
      ) : null}

      {categories.data && categories.data.length > 0 ? (
        <ul className="flex flex-wrap gap-2 rounded-2xl border bg-card p-4" aria-label="Platform categories">
          {categories.data.map((category) => (
            <li key={category.id} className="rounded-full bg-muted px-3.5 py-1.5 text-sm font-medium">
              {category.name}
            </li>
          ))}
        </ul>
      ) : null}

      <section className="flex flex-col gap-3">
        <h2 className="font-display text-lg font-semibold">Your requests</h2>

        {requests.isLoading ? <Skeleton className="h-16 w-full" /> : null}

        {requests.isError ? (
          <ErrorState
            message={requests.error instanceof ApiError ? requests.error.message : undefined}
            onRetry={() => void requests.refetch()}
          />
        ) : null}

        {requests.data && requests.data.length === 0 ? (
          <p className="text-sm text-muted-foreground">You have not requested any categories yet.</p>
        ) : null}

        <ul className="flex flex-col gap-2">
          {(requests.data ?? []).map((request) => (
            <li key={request.id} className="rounded-2xl border bg-card p-4">
              <div className="flex items-center justify-between gap-3">
                <div>
                  <p className="text-sm font-medium">{request.name}</p>
                  <p className="text-xs text-muted-foreground">
                    {KIND_LABELS[request.kind]} · {new Date(request.createdAt).toLocaleDateString()}
                  </p>
                </div>
                <Badge variant={request.status === "APPROVED" ? "default" : "secondary"}>
                  {REQUEST_STATUS_LABELS[request.status]}
                </Badge>
              </div>
              {request.status === "REJECTED" && request.reviewNote ? (
                <p className="mt-2 text-sm text-muted-foreground">{request.reviewNote}</p>
              ) : null}
            </li>
          ))}
        </ul>
      </section>

      {isRequesting ? <CategoryRequestDialog onClose={() => setIsRequesting(false)} /> : null}
    </div>
  );
}
