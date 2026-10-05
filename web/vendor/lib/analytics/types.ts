export type ReportPeriod = { from: string; to: string; days: number };

export type Figures = {
  orders: number;
  foodSales: number;
  total: number;
  deliveryFees: number;
  serviceFees: number;
  driverFees: number;
  averageOrder: number;
  refundedOrders: number;
  refundedFoodSales: number;
  grossFoodSales: number;
};

export type Day = {
  date: string;
  orders: number;
  foodSales: number;
  total: number;
  refundedFoodSales: number;
  deliveryFees: number;
  serviceFees: number;
  driverFees: number;
};

export type Product = { name: string; quantity: number; foodSales: number };

export type HourCell = { weekday: number; hour: number; orders: number };

export type LocationSales = { id: string; name: string; orders: number; foodSales: number };

export type SalesReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  daily: Day[];
  topProducts: Product[];
  hourly: HourCell[];
  locations: LocationSales[];
};

export type CustomerCounts = { unique: number; newCustomers: number; returning: number };

export type CustomerDay = { date: string; newCustomers: number; returningCustomers: number };

export type FrequencyBucket = { label: string; customers: number };

export type CustomersReport = {
  currency: string;
  period: ReportPeriod;
  current: CustomerCounts;
  previous: CustomerCounts;
  orders: number;
  previousOrders: number;
  ordersPerCustomer: number;
  previousOrdersPerCustomer: number;
  daily: CustomerDay[];
  frequency: FrequencyBucket[];
};

export type EarningsReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  lifetime: Figures;
  daily: Day[];
  locations: LocationSales[];
};

export type PaymentStatus = "PENDING" | "CAPTURED" | "FAILED" | "REFUND_PENDING" | "REFUNDED" | "REFUND_FAILED";

export type LedgerTotals = {
  collectedCount: number;
  collectedAmount: number;
  refundedCount: number;
  refundedAmount: number;
  refundsPending: number;
  refundsFailed: number;
};

export type VendorTransaction = {
  paymentId: string;
  orderId: string;
  orderReference: string | null;
  status: PaymentStatus;
  charged: number;
  restaurantShare: number;
  deliveryFee: number;
  serviceFee: number;
  createdAt: string;
  capturedAt: string | null;
  refundedAt: string | null;
};

export type VendorLedger = {
  currency: string;
  totals: LedgerTotals;
  items: VendorTransaction[];
  page: number;
  size: number;
  total: number;
};
