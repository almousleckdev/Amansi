"use client";

import { useState } from "react";
import { useQueries, useQuery } from "@tanstack/react-query";
import { Lightbulb } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import type { CategorySuggestion, CuisineCategory, SuggestionAction } from "@/lib/category-suggestions/types";
import { KIND_LABELS } from "@/lib/category-suggestions/types";
import { ApiError } from "@/types/api";
import { SuggestionReviewDialog } from "./suggestion-review-dialog";

export function CategorySuggestions() {
  const { can } = useAuth();
  const [review, setReview] = useState<{ suggestion: CategorySuggestion; action: SuggestionAction } | null>(null);

  const suggestions = useQuery({
    queryKey: ["category-suggestions"],
    queryFn: () => clientFetch<CategorySuggestion[]>("/api/category-suggestions"),
  });

  const kinds = [...new Set((suggestions.data ?? []).map((suggestion) => suggestion.kind))];
  const categoriesByKind = useQueries({
    queries: kinds.map((kind) => ({
      queryKey: ["categories", kind],
      queryFn: () => clientFetch<CuisineCategory[]>(`/api/categories?kind=${kind}`),
    })),
  });
  const categoriesFor = (kind: string): CuisineCategory[] => categoriesByKind[kinds.indexOf(kind)]?.data ?? [];

  const canReview = can("CATEGORY_SUGGESTION_REVIEW");

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Category suggestions</h1>
        <p className="text-sm text-muted-foreground">
          Categories suggested by vendors during registration. Approve them as new categories, merge them into an existing
          one, or reject them.
        </p>
      </div>

      {suggestions.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
        </div>
      ) : null}

      {suggestions.isError ? (
        <ErrorState
          message={suggestions.error instanceof ApiError ? suggestions.error.message : undefined}
          onRetry={() => void suggestions.refetch()}
        />
      ) : null}

      {suggestions.data && suggestions.data.length === 0 ? (
        <EmptyState icon={Lightbulb} title="No pending suggestions" description="Vendor category suggestions will appear here." />
      ) : null}

      {suggestions.data && suggestions.data.length > 0 ? (
        <div className="rounded-lg border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Suggested category</TableHead>
                <TableHead>Type</TableHead>
                <TableHead>Suggested on</TableHead>
                {canReview ? <TableHead className="text-right">Actions</TableHead> : null}
              </TableRow>
            </TableHeader>
            <TableBody>
              {suggestions.data.map((suggestion) => (
                <TableRow key={suggestion.id}>
                  <TableCell className="font-medium">{suggestion.suggestedName}</TableCell>
                  <TableCell className="text-muted-foreground">{KIND_LABELS[suggestion.kind] ?? suggestion.kind}</TableCell>
                  <TableCell className="text-muted-foreground">{new Date(suggestion.createdAt).toLocaleDateString()}</TableCell>
                  {canReview ? (
                    <TableCell>
                      <div className="flex justify-end gap-2">
                        <Button size="sm" onClick={() => setReview({ suggestion, action: "approve" })}>
                          Approve
                        </Button>
                        <Button
                          size="sm"
                          variant="outline"
                          disabled={categoriesFor(suggestion.kind).length === 0}
                          onClick={() => setReview({ suggestion, action: "merge" })}
                        >
                          Merge
                        </Button>
                        <Button size="sm" variant="outline" onClick={() => setReview({ suggestion, action: "reject" })}>
                          Reject
                        </Button>
                      </div>
                    </TableCell>
                  ) : null}
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {review ? (
        <SuggestionReviewDialog
          key={`${review.suggestion.id}-${review.action}`}
          suggestion={review.suggestion}
          action={review.action}
          categories={categoriesFor(review.suggestion.kind)}
          onClose={() => setReview(null)}
        />
      ) : null}
    </div>
  );
}
