export type CategoryKind = "MENU" | "CUISINE" | "DIETARY" | "TAG";

export const CATEGORY_KINDS: readonly CategoryKind[] = ["MENU", "CUISINE", "DIETARY", "TAG"];

export type CategoryStatus = "ACTIVE" | "DEPRECATED";

export type ManagedCategory = {
  id: string;
  kind: CategoryKind;
  name: string;
  displayOrder: number;
  status: CategoryStatus;
};

export function isCategoryKind(value: string | null): value is CategoryKind {
  return value !== null && (CATEGORY_KINDS as readonly string[]).includes(value);
}
