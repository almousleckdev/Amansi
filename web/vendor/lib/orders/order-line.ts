import type { Money } from "@/lib/menu/money";

export type OrderLine = {
  productName: string;
  imageUrl: string | null;
  options: { name: string }[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};
