"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Lightbulb } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { filterSuggestions, suggestionKinds } from "@/lib/category-suggestions/filter";
import type { CategorySuggestion } from "@/lib/category-suggestions/category-suggestion";
import type { SuggestionAction } from "@/lib/category-suggestions/suggestion-action";
import { KIND_LABELS } from "@/lib/category-suggestions/types";
import { ApiError } from "@/types/api-error";
import { SuggestionReviewDialog } from "./suggestion-review-dialog";

export function CategorySuggestions() {
  const { can } = useAuth();
  const [review, setReview] = useState<{ suggestion: CategorySuggestion; action: SuggestionAction } | null>(null);

  const [search, setSearch] = useState("");
  const [kindFilter, setKindFilter] = useState<string>(ALL_OPTIONS);

  const suggestions = useQuery({
    queryKey: ["category-suggestions"],
    queryFn: () => clientFetch<CategorySuggestion[]>("/api/category-suggestions"),
  });

  const kinds = useMemo(() => suggestionKinds(suggestions.data ?? []), [suggestions.data]);
  const visible = useMemo(
    () => filterSuggestions(suggestions.data ?? [], { kind: kindFilter, search }),
    [suggestions.data, kindFilter, search],
  );

  const canReview = can("CATEGORY_SUGGESTION_REVIEW");

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Category suggestions"
        description="Categories suggested by vendors during registration. Approve them as new categories, merge them into an existing one, or reject them."
      />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Suggested name" label="Search suggestions" />}
        activeCount={(kindFilter !== ALL_OPTIONS ? 1 : 0) + (search.trim() !== "" ? 1 : 0)}
        onClear={() => {
          setSearch("");
          setKindFilter(ALL_OPTIONS);
        }}
        summary={suggestions.data ? `${visible.length} of ${suggestions.data.length} suggestions` : undefined}
      >
        <FilterSelect
          label="Type"
          allLabel="All types"
          value={kindFilter}
          options={kinds.map((value) => ({ value, label: KIND_LABELS[value] ?? value }))}
          onChange={setKindFilter}
        />
      </FilterBar>

      {suggestions.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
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

      {suggestions.data && suggestions.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={Lightbulb} title="No suggestion found" description="Nothing matches the current filters." />
      ) : null}

      {visible.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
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
              {visible.map((suggestion) => (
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
                        <Button size="sm" variant="outline" onClick={() => setReview({ suggestion, action: "merge" })}>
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
          onClose={() => setReview(null)}
        />
      ) : null}
    </div>
  );
}
