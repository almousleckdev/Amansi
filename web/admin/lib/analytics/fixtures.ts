import type { AdminLedger } from "./admin-ledger";
import type { AdminTransaction } from "./admin-transaction";
import type { BalancesPage } from "./balances-page";
import type { CommissionsReport } from "./commissions-report";
import type { Day } from "./day";
import type { Figures } from "./figures";
import type { OverviewReport } from "./overview-report";
import type { PlatformSalesReport } from "./platform-sales-report";

export function figures(overrides: Partial<Figures> = {}): Figures {
  return {
    orders: 5,
    foodSales: 24999,
    total: 33000,
    deliveryFees: 4000,
    serviceFees: 3750,
    driverFees: 750,
    averageOrder: 5000,
    refundedOrders: 1,
    refundedFoodSales: 4000,
    grossFoodSales: 28999,
    ...overrides,
  };
}

export function day(date: string, overrides: Partial<Day> = {}): Day {
  return { date, orders: 1, foodSales: 5000, total: 6550, refundedFoodSales: 0, deliveryFees: 800, serviceFees: 750, driverFees: 150, ...overrides };
}

const DAYS = [day("2026-09-24"), day("2026-09-25", { orders: 2, total: 13100, serviceFees: 1500, driverFees: 300 }), day("2026-09-26", { orders: 2, total: 13100, serviceFees: 1500, driverFees: 300 })];

export function overviewReport(overrides: Partial<OverviewReport> = {}): OverviewReport {
  return {
    currency: "XOF",
    period: { from: "2026-09-24", to: "2026-09-26", days: 3 },
    current: figures(),
    previous: figures({ orders: 2, total: 12000, foodSales: 9000, serviceFees: 1350, refundedFoodSales: 0, refundedOrders: 0 }),
    customers: { unique: 4, newCustomers: 3, returning: 1 },
    previousCustomers: { unique: 2, newCustomers: 2, returning: 0 },
    activeBusinesses: 2,
    previousActiveBusinesses: 1,
    daily: DAYS,
    topBusinesses: [
      { id: "b-1", name: "Chez Awa", orders: 4, foodSales: 15000, serviceFees: 3000, driverFees: 600, total: 20000 },
      { id: "b-2", name: "Chez Bakary", orders: 1, foodSales: 9999, serviceFees: 750, driverFees: 150, total: 11549 },
    ],
    pipeline: { PENDING_PAYMENT: 1, PLACED: 5, ACCEPTED: 1, PREPARING: 0, READY_FOR_PICKUP: 0 },
    ...overrides,
  };
}

export function platformSalesReport(overrides: Partial<PlatformSalesReport> = {}): PlatformSalesReport {
  const overview = overviewReport();
  return {
    currency: "XOF",
    period: overview.period,
    current: overview.current,
    previous: overview.previous,
    daily: DAYS,
    businesses: overview.topBusinesses,
    topProducts: [{ name: "Riz gras", quantity: 8, foodSales: 20000 }],
    hourly: [{ weekday: 5, hour: 19, orders: 3 }],
    ...overrides,
  };
}

export function commissionsReport(overrides: Partial<CommissionsReport> = {}): CommissionsReport {
  const overview = overviewReport();
  return {
    currency: "XOF",
    period: overview.period,
    current: overview.current,
    previous: overview.previous,
    daily: DAYS,
    businesses: [
      { id: "b-2", name: "Chez Bakary", orders: 1, foodSales: 9999, serviceFees: 750, driverFees: 150, total: 11549 },
      { id: "b-1", name: "Chez Awa", orders: 4, foodSales: 15000, serviceFees: 3000, driverFees: 600, total: 20000 },
    ],
    ...overrides,
  };
}

export function payouts(overrides: Partial<BalancesPage> = {}): BalancesPage {
  return {
    currency: "XOF",
    items: [
      { id: "b-1", name: "Chez Awa", orders: 5, grossFoodSales: 21000, refundedFoodSales: 4000, awaitingPayout: 17000, lastSaleAt: "2026-09-26T11:30:00Z" },
      { id: "b-2", name: "Chez Bakary", orders: 1, grossFoodSales: 9999, refundedFoodSales: 0, awaitingPayout: 9999, lastSaleAt: "2026-09-25T12:00:00Z" },
    ],
    page: 0,
    size: 20,
    total: 2,
    awaitingPayoutTotal: 26999,
    ...overrides,
  };
}

export function transaction(overrides: Partial<AdminTransaction> = {}): AdminTransaction {
  return {
    paymentId: "pay-1",
    orderId: "order-1",
    orderReference: "AMS-ONE",
    businessName: "Chez Awa",
    status: "CAPTURED",
    amount: 6550,
    restaurantShare: 5000,
    deliveryFee: 800,
    serviceFee: 750,
    provider: "STRIPE",
    providerReference: "pi_one",
    createdAt: "2026-09-24T09:59:00Z",
    capturedAt: "2026-09-24T10:00:00Z",
    refundedAt: null,
    ...overrides,
  };
}

export function ledger(overrides: Partial<AdminLedger> = {}): AdminLedger {
  return {
    currency: "XOF",
    totals: { collectedCount: 3, collectedAmount: 16650, refundedCount: 1, refundedAmount: 5550, refundsPending: 1, refundsFailed: 2 },
    items: [
      transaction(),
      transaction({
        paymentId: "pay-3",
        orderId: "order-3",
        orderReference: "AMS-THREE",
        providerReference: "pi_three",
        status: "REFUND_FAILED",
        amount: 5550,
      }),
    ],
    page: 0,
    size: 20,
    total: 2,
    ...overrides,
  };
}
