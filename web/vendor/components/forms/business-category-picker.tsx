"use client";

import { useEffect, useMemo, useRef } from "react";
import { useQuery } from "@tanstack/react-query";
import { Loader2 } from "lucide-react";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectGroup, SelectItem, SelectLabel, SelectTrigger, SelectValue } from "@/components/ui/select";
import { clientFetch } from "@/lib/api/client";
import { categoryIdsUnder } from "@/lib/categories/category-ids-under";
import type { CategoryTreeNode } from "@/lib/categories/category-tree-node";
import { flattenCategoryTree } from "@/lib/categories/flatten-category-tree";
import { splitVerticalsByBusinessType } from "@/lib/categories/split-verticals-by-business-type";
import { CategoryChip } from "./category-chip";
import { CategorySuggestionField } from "./category-suggestion-field";

type BusinessCategoryPickerProps = {
  businessType: string | undefined;
  businessTypeLabel: string | undefined;
  primaryCategoryId: string | undefined;
  onPrimaryCategoryChange: (value: string) => void;
  primaryError: string | undefined;
  additionalIds: string[];
  onAdditionalIdsChange: (value: string[]) => void;
  allowSuggestions?: boolean;
  suggestions: string[];
  onSuggestionsChange: (value: string[]) => void;
};

export function BusinessCategoryPicker(props: BusinessCategoryPickerProps) {
  const { businessType, businessTypeLabel, primaryCategoryId, additionalIds } = props;
  const pickedByHand = useRef(false);

  const { data: tree, isLoading } = useQuery({
    queryKey: ["categories", "tree"],
    queryFn: () => clientFetch<CategoryTreeNode[]>("/api/categories/tree"),
  });

  const { recommended, others } = useMemo(() => splitVerticalsByBusinessType(tree ?? [], businessType), [tree, businessType]);
  const primary = (tree ?? []).find((vertical) => vertical.id === primaryCategoryId);
  const subcategories = useMemo(() => flattenCategoryTree(primary?.children ?? []), [primary]);
  const otherVerticals = (tree ?? []).filter((vertical) => vertical.id !== primaryCategoryId);

  useEffect(() => {
    if (!pickedByHand.current && recommended.length > 0 && recommended[0].id !== primaryCategoryId) {
      choosePrimary(recommended[0].id, false);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [recommended]);

  function choosePrimary(id: string, byHand: boolean) {
    pickedByHand.current = byHand || pickedByHand.current;
    const previous = (tree ?? []).find((vertical) => vertical.id === primaryCategoryId);
    const dropped = new Set([id, ...(previous ? categoryIdsUnder(previous) : [])]);
    props.onPrimaryCategoryChange(id);
    props.onAdditionalIdsChange(additionalIds.filter((item) => !dropped.has(item)));
  }

  function toggle(id: string) {
    props.onAdditionalIdsChange(additionalIds.includes(id) ? additionalIds.filter((item) => item !== id) : [...additionalIds, id]);
  }

  if (isLoading) {
    return (
      <div className="flex items-center gap-2 text-sm text-muted-foreground">
        <Loader2 className="size-4 animate-spin" />
        Loading categories…
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-5">
      <div className="flex flex-col gap-2">
        <Label htmlFor="primaryCategoryId">Primary category</Label>
        <p className="text-xs text-muted-foreground">
          {businessTypeLabel
            ? `The main thing your ${businessTypeLabel.toLowerCase()} sells. Customers find you through it.`
            : "Choose your business type first, then the main thing you sell. Customers find you through it."}
        </p>
        <Select value={primaryCategoryId ?? ""} onValueChange={(id) => choosePrimary(id, true)}>
          <SelectTrigger id="primaryCategoryId" className="w-full data-[size=default]:h-11">
            <SelectValue placeholder="Select your primary category" />
          </SelectTrigger>
          <SelectContent>
            {recommended.length > 0 ? (
              <SelectGroup>
                <SelectLabel>Recommended for you</SelectLabel>
                {recommended.map((vertical) => (
                  <SelectItem key={vertical.id} value={vertical.id}>
                    {vertical.name}
                  </SelectItem>
                ))}
              </SelectGroup>
            ) : null}
            <SelectGroup>
              {recommended.length > 0 ? <SelectLabel>Other categories</SelectLabel> : null}
              {others.map((vertical) => (
                <SelectItem key={vertical.id} value={vertical.id}>
                  {vertical.name}
                </SelectItem>
              ))}
            </SelectGroup>
          </SelectContent>
        </Select>
        {props.primaryError ? <p className="text-sm text-destructive">{props.primaryError}</p> : null}
      </div>

      {primary && subcategories.length > 0 ? (
        <div className="flex flex-col gap-2">
          <Label>What do you offer in {primary.name}?</Label>
          <p className="text-xs text-muted-foreground">Optional. Pick everything that applies.</p>
          <div className="flex flex-wrap gap-2">
            {subcategories.map((choice) => (
              <CategoryChip key={choice.id} label={choice.path} selected={additionalIds.includes(choice.id)} onToggle={() => toggle(choice.id)} />
            ))}
          </div>
        </div>
      ) : null}

      {primary && otherVerticals.length > 0 ? (
        <div className="flex flex-col gap-2">
          <Label>Do you also sell something else?</Label>
          <p className="text-xs text-muted-foreground">
            For example a restaurant that also sells drinks can add Coffee &amp; Tea. Optional.
          </p>
          <div className="flex flex-wrap gap-2">
            {otherVerticals.map((vertical) => (
              <CategoryChip key={vertical.id} label={vertical.name} selected={additionalIds.includes(vertical.id)} onToggle={() => toggle(vertical.id)} />
            ))}
          </div>
        </div>
      ) : null}

      {props.allowSuggestions === false ? null : (
        <CategorySuggestionField suggestions={props.suggestions} onSuggestionsChange={props.onSuggestionsChange} />
      )}
    </div>
  );
}
