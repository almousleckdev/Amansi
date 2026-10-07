import type { CategorySuggestion } from "./category-suggestion";

export function filterSuggestions(
  suggestions: CategorySuggestion[],
  filters: { kind: string; search: string },
): CategorySuggestion[] {
  const term = filters.search.trim().toLowerCase();
  return suggestions.filter(
    (suggestion) =>
      (filters.kind === "ALL" || suggestion.kind === filters.kind) &&
      (term === "" || suggestion.suggestedName.toLowerCase().includes(term)),
  );
}

export function suggestionKinds(suggestions: CategorySuggestion[]): string[] {
  return [...new Set(suggestions.map((suggestion) => suggestion.kind))];
}
