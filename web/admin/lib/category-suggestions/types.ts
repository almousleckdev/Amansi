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

export type SuggestionAction = "approve" | "reject" | "merge";
