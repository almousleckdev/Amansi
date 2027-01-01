import type { TableOrder } from "./table-order";

export type AdminTableOrder = {
  businessId: string;
  businessName: string;
  locationName: string;
  tableNumber: number;
  order: TableOrder;
};
