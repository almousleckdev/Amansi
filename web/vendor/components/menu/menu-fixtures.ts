import type { OptionGroup } from "@/lib/menu/option-group";
import type { Product } from "@/lib/menu/product";

const xof = (amountMinorUnits: number) => ({ amountMinorUnits, currency: "XOF" });

export function buildOptionGroup(overrides: Partial<OptionGroup> = {}): OptionGroup {
  return {
    id: "g-1",
    name: "Size",
    required: true,
    minSelections: 1,
    maxSelections: 1,
    displayOrder: 0,
    options: [
      { id: "o-1", name: "Small", priceDelta: xof(0), displayOrder: 0 },
      { id: "o-2", name: "Large", priceDelta: xof(1000), displayOrder: 1 },
    ],
    ...overrides,
  };
}

export function buildProduct(overrides: Partial<Product> = {}): Product {
  return {
    id: "p-1",
    categoryId: "c-1",
    name: "Poulet braisé",
    description: "Grillé au charbon",
    basePrice: xof(4500),
    images: [],
    status: "ACTIVE",
    optionGroups: [],
    ...overrides,
  };
}

export function buildImages(count: number) {
  return Array.from({ length: count }, (_, index) => ({ id: `img-${index + 1}`, url: `https://img.test/${index + 1}.png` }));
}
