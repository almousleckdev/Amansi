import type { DishSelection } from "./dish-selection";

export type PromotionCoverage = {
  selection: DishSelection;
  itemIds: string[];
  activeDays: string[] | null;
  activeFrom: string | null;
  activeUntil: string | null;
};
