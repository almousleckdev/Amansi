import type { Money } from "./money";
import type { ProductStatus } from "./product-status";
import type { OptionGroup } from "./option-group";
import type { ProductImage } from "./product-image";

export type Product = {
  id: string;
  categoryId: string;
  name: string;
  description: string | null;
  basePrice: Money;
  images: ProductImage[];
  status: ProductStatus;
  optionGroups: OptionGroup[];
};
