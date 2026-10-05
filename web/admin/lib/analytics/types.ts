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

export type BusinessSales = {
  id: string;
  name: string;
  orders: number;
  foodSales: number;
  serviceFees: number;
  driverFees: number;
  total: number;
};

export type CustomerCounts = { unique: number; newCustomers: number; returning: number };

export type OverviewReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  customers: CustomerCounts;
  previousCustomers: CustomerCounts;
  activeBusinesses: number;
  previousActiveBusinesses: number;
  daily: Day[];
  topBusinesses: BusinessSales[];
  pipeline: Record<"PENDING_PAYMENT" | "PLACED" | "ACCEPTED" | "PREPARING" | "READY_FOR_PICKUP", number>;
};

export type PlatformSalesReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  daily: Day[];
  businesses: BusinessSales[];
  topProducts: Product[];
  hourly: HourCell[];
};

export type CommissionsReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  daily: Day[];
  businesses: BusinessSales[];
};

export type Balance = {
  id: string;
  name: string;
  orders: number;
  grossFoodSales: number;
  refundedFoodSales: number;
  awaitingPayout: number;
  lastSaleAt: string;
};

export type BalancesPage = {
  currency: string;
  items: Balance[];
  page: number;
  size: number;
  total: number;
  awaitingPayoutTotal: number;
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

export type AdminTransaction = {
  paymentId: string;
  orderId: string;
  orderReference: string | null;
  businessName: string | null;
  status: PaymentStatus;
  amount: number;
  restaurantShare: number;
  deliveryFee: number;
  serviceFee: number;
  provider: string;
  providerReference: string;
  createdAt: string;
  capturedAt: string | null;
  refundedAt: string | null;
};

export type AdminLedger = {
  currency: string;
  totals: LedgerTotals;
  items: AdminTransaction[];
  page: number;
  size: number;
  total: number;
};

export function platformEarnings(figures: { serviceFees: number; driverFees: number }): number {
  return figures.serviceFees + figures.driverFees;
}
