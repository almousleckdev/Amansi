import type { DiscountKind } from "./discount-kind";
import type { DishSelection } from "./dish-selection";

export const SIMPLE_KINDS: DiscountKind[] = ["PERCENTAGE", "FIXED"];

const SMALLEST_SET_MENU = 2;

export function availableKinds(selection: DishSelection, itemIds: string[]): DiscountKind[] {
  if (selection === "MENU") return SIMPLE_KINDS;
  const canBeASetMenu = selection === "DISHES" && itemIds.length >= SMALLEST_SET_MENU;
  return [...SIMPLE_KINDS, "ONE_FREE", ...(canBeASetMenu ? (["SET_PRICE"] as const) : [])];
}
