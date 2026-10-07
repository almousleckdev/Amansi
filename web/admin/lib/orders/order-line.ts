import type { Money } from "./money";
import type { OrderLineOption } from "./order-line-option";

export type OrderLine = {
  id: string;
  productId: string;
  productName: string;
  imageUrl: string | null;
  options: OrderLineOption[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};
