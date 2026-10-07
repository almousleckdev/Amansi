import type { Order } from "./order";

export type AdminOrder = {
  customerId: string;
  cancelReason: string | null;
  driverFee: number;
  order: Order;
};
