export type CategorySuggestion = {
  id: string;
  kind: string;
  suggestedName: string;
  businessId: string;
  status: string;
  createdAt: string;
};

export type CuisineCategory = {
  id: string;
  name: string;
  displayOrder: number;
};

export const KIND_LABELS: Record<string, string> = {
  CUISINE: "Cuisine type",
  MENU: "Menu category",
  DIETARY: "Dietary tag",
  TAG: "Tag",
};

export type SuggestionAction = "approve" | "reject" | "merge";
