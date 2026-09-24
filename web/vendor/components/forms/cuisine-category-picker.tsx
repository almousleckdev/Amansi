"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Check, Loader2, Plus, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { clientFetch } from "@/lib/api/client";
import { cn } from "@/lib/utils";

type Category = {
  id: string;
  kind: string;
  name: string;
  displayOrder: number;
  status: string;
};

export function CuisineCategoryPicker({
  businessType,
  selectedIds,
  onSelectedIdsChange,
  suggestions,
  onSuggestionsChange,
}: {
  businessType: string | undefined;
  selectedIds: string[];
  onSelectedIdsChange: (value: string[]) => void;
  suggestions: string[];
  onSuggestionsChange: (value: string[]) => void;
}) {
  const [draft, setDraft] = useState("");

  const { data: categories, isLoading } = useQuery({
    queryKey: ["categories", "CUISINE", businessType],
    queryFn: () => clientFetch<Category[]>(`/api/categories?kind=CUISINE&businessType=${businessType}`),
    enabled: Boolean(businessType),
  });

  function toggle(id: string) {
    onSelectedIdsChange(selectedIds.includes(id) ? selectedIds.filter((item) => item !== id) : [...selectedIds, id]);
  }

  function addSuggestion() {
    const name = draft.trim();
    if (!name || suggestions.some((item) => item.toLowerCase() === name.toLowerCase())) {
      setDraft("");
      return;
    }
    onSuggestionsChange([...suggestions, name]);
    setDraft("");
  }

  if (!businessType) {
    return <p className="text-sm text-muted-foreground">Select a business type to see relevant categories.</p>;
  }

  return (
    <div className="flex flex-col gap-4">
      {isLoading ? (
        <div className="flex items-center gap-2 text-sm text-muted-foreground">
          <Loader2 className="size-4 animate-spin" />
          Loading categories…
        </div>
      ) : (
        <div className="flex flex-wrap gap-2">
          {(categories ?? []).map((category) => {
            const isSelected = selectedIds.includes(category.id);
            return (
              <button
                key={category.id}
                type="button"
                onClick={() => toggle(category.id)}
                className={cn(
                  "flex items-center gap-1.5 rounded-full border px-3 py-1.5 text-sm transition-colors",
                  isSelected
                    ? "border-primary bg-primary text-primary-foreground"
                    : "border-input bg-transparent text-foreground hover:bg-muted/50",
                )}
              >
                {isSelected ? <Check className="size-3.5" /> : null}
                {category.name}
              </button>
            );
          })}
        </div>
      )}

      <div className="flex flex-col gap-2">
        <p className="text-sm font-medium">Suggest a category</p>
        <p className="text-xs text-muted-foreground">
          Can&apos;t find yours? Suggest it and the Amansi team will review it before it becomes available.
        </p>
        <div className="flex gap-2">
          <Input
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
            onKeyDown={(event) => {
              if (event.key === "Enter") {
                event.preventDefault();
                addSuggestion();
              }
            }}
            placeholder="e.g. Ethiopian"
            className="h-11"
          />
          <Button type="button" variant="outline" className="h-11 gap-1.5" onClick={addSuggestion} disabled={!draft.trim()}>
            <Plus className="size-4" />
            Suggest
          </Button>
        </div>
        {suggestions.length > 0 ? (
          <div className="flex flex-wrap gap-2">
            {suggestions.map((name) => (
              <span
                key={name}
                className="flex items-center gap-1.5 rounded-full border border-dashed px-3 py-1.5 text-sm text-muted-foreground"
              >
                {name} · pending review
                <button
                  type="button"
                  aria-label={`Remove suggestion ${name}`}
                  onClick={() => onSuggestionsChange(suggestions.filter((item) => item !== name))}
                >
                  <X className="size-3.5" />
                </button>
              </span>
            ))}
          </div>
        ) : null}
      </div>
    </div>
  );
}
