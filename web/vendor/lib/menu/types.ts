export type Money = { amountMinorUnits: number; currency: string };

export type ProductStatus = "ACTIVE" | "INACTIVE";

export type MenuOption = { id: string; name: string; priceDelta: Money; displayOrder: number };

export type OptionGroup = {
  id: string;
  name: string;
  required: boolean;
  minSelections: number;
  maxSelections: number;
  displayOrder: number;
  options: MenuOption[];
};

export type Product = {
  id: string;
  categoryId: string;
  name: string;
  description: string | null;
  basePrice: Money;
  imageUrl: string | null;
  status: ProductStatus;
  optionGroups: OptionGroup[];
};

export type MenuGroup = { id: string; name: string; displayOrder: number; productIds: string[] };

export type MenuCategory = { id: string; name: string; displayOrder: number };
