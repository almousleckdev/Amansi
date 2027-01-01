import type { OrderStatus } from "./order-status";

export type TableOrderStatus = Exclude<OrderStatus, "READY_FOR_PICKUP" | "DELIVERED"> | "SERVED";
