import type { CustomersReport } from "./customers-report";
import type { EarningsReport } from "./earnings-report";
import type { Figures } from "./figures";
import type { SalesReport } from "./sales-report";
import type { VendorLedger } from "./vendor-ledger";

export function figures(overrides: Partial<Figures> = {}): Figures {
  return {
    orders: 4,
    foodSales: 15000,
    total: 20000,
    deliveryFees: 3200,
    serviceFees: 3000,
    driverFees: 600,
    averageOrder: 3750,
    refundedOrders: 1,
    refundedFoodSales: 4000,
    grossFoodSales: 19000,
    ...overrides,
  };
}

export function salesReport(overrides: Partial<SalesReport> = {}): SalesReport {
  return {
    currency: "XOF",
    period: { from: "2026-09-24", to: "2026-09-26", days: 3 },
    current: figures(),
    previous: figures({ orders: 2, foodSales: 10000, averageOrder: 5000, refundedFoodSales: 0, grossFoodSales: 10000 }),
    daily: [
      { date: "2026-09-24", orders: 1, foodSales: 5000, total: 6550, refundedFoodSales: 0, deliveryFees: 0, serviceFees: 0, driverFees: 0 },
      { date: "2026-09-25", orders: 1, foodSales: 3000, total: 4550, refundedFoodSales: 4000, deliveryFees: 0, serviceFees: 0, driverFees: 0 },
      { date: "2026-09-26", orders: 2, foodSales: 7000, total: 9100, refundedFoodSales: 0, deliveryFees: 0, serviceFees: 0, driverFees: 0 },
    ],
    topProducts: [
      { name: "Riz gras", quantity: 7, foodSales: 15000 },
      { name: "Tô", quantity: 2, foodSales: 2000 },
    ],
    hourly: [
      { weekday: 4, hour: 10, orders: 1 },
      { weekday: 5, hour: 19, orders: 3 },
    ],
    locations: [{ id: "loc-1", name: "Awa Hamdallaye", orders: 4, foodSales: 15000 }],
    delivery: { orders: 3, foodSales: 11000 },
    table: { orders: 1, foodSales: 4000 },
    ...overrides,
  };
}

export function customersReport(overrides: Partial<CustomersReport> = {}): CustomersReport {
  return {
    currency: "XOF",
    period: { from: "2026-09-24", to: "2026-09-26", days: 3 },
    current: { unique: 3, newCustomers: 2, returning: 1 },
    previous: { unique: 1, newCustomers: 1, returning: 0 },
    orders: 4,
    previousOrders: 1,
    ordersPerCustomer: 4 / 3,
    previousOrdersPerCustomer: 1,
    daily: [
      { date: "2026-09-24", newCustomers: 1, returningCustomers: 0 },
      { date: "2026-09-25", newCustomers: 0, returningCustomers: 1 },
    ],
    frequency: [
      { label: "1", customers: 2 },
      { label: "2", customers: 1 },
      { label: "3-4", customers: 0 },
      { label: "5+", customers: 0 },
    ],
    ...overrides,
  };
}

export function earningsReport(overrides: Partial<EarningsReport> = {}): EarningsReport {
  return {
    currency: "XOF",
    period: { from: "2026-09-24", to: "2026-09-26", days: 3 },
    current: figures(),
    previous: figures({ foodSales: 10000, refundedFoodSales: 0, grossFoodSales: 10000, refundedOrders: 0 }),
    lifetime: figures({ orders: 5, foodSales: 17000, refundedOrders: 1, refundedFoodSales: 4000, grossFoodSales: 21000 }),
    daily: salesReport().daily,
    locations: [
      { id: "loc-1", name: "Awa Hamdallaye", orders: 4, foodSales: 12000 },
      { id: "loc-2", name: "Awa ACI", orders: 1, foodSales: 3000 },
    ],
    ...overrides,
  };
}

export function ledger(overrides: Partial<VendorLedger> = {}): VendorLedger {
  return {
    currency: "XOF",
    totals: { collectedCount: 3, collectedAmount: 16650, refundedCount: 1, refundedAmount: 5550, refundsPending: 1, refundsFailed: 0 },
    items: [
      {
        paymentId: "pay-1",
        orderId: "order-1",
        orderReference: "AMS-ONE",
        status: "CAPTURED",
        charged: 6550,
        restaurantShare: 5000,
        deliveryFee: 800,
        serviceFee: 750,
        createdAt: "2026-09-24T09:59:00Z",
        capturedAt: "2026-09-24T10:00:00Z",
        refundedAt: null,
      },
      {
        paymentId: "pay-3",
        orderId: "order-3",
        orderReference: "AMS-THREE",
        status: "REFUNDED",
        charged: 5550,
        restaurantShare: 4000,
        deliveryFee: 800,
        serviceFee: 750,
        createdAt: "2026-09-25T19:59:00Z",
        capturedAt: "2026-09-25T20:00:00Z",
        refundedAt: "2026-09-26T01:00:00Z",
      },
    ],
    page: 0,
    size: 20,
    total: 2,
    ...overrides,
  };
}
