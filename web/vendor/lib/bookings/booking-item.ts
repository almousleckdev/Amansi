import type { Money } from "@/lib/menu/money";

export type BookingItem = {
  productId: string;
  productName: string;
  imageUrl: string | null;
  options: { id: string; name: string }[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};
