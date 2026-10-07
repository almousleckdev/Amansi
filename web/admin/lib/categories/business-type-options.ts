import type { BusinessType } from "./business-type";

export const BUSINESS_TYPE_OPTIONS: { value: BusinessType; label: string }[] = [
  { value: "RESTAURANT", label: "Restaurant" },
  { value: "FAST_FOOD", label: "Fast food" },
  { value: "COFFEE_SHOP", label: "Coffee shop" },
  { value: "BAKERY_PATISSERIE", label: "Bakery & pâtisserie" },
  { value: "DESSERT_SHOP", label: "Dessert shop" },
  { value: "FOOD_TRUCK", label: "Food truck" },
  { value: "GROCERY_STORE", label: "Grocery store or supermarket" },
  { value: "FRESH_MARKET", label: "Fresh market" },
  { value: "FLORIST_GIFT_SHOP", label: "Florist or gift shop" },
  { value: "OTHER", label: "Other" },
];
