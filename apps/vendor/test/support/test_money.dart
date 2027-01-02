import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:vendor_app/features/money/data/channel_sales.dart';
import 'package:vendor_app/features/money/data/day_sales.dart';
import 'package:vendor_app/features/money/data/earnings_report.dart';
import 'package:vendor_app/features/money/data/hour_orders.dart';
import 'package:vendor_app/features/money/data/order_payment.dart';
import 'package:vendor_app/features/money/data/payment_status.dart';
import 'package:vendor_app/features/money/data/ranked_sales.dart';
import 'package:vendor_app/features/money/data/sales_figures.dart';
import 'package:vendor_app/features/money/data/sales_report.dart';
import 'package:vendor_app/features/money/data/subscription.dart';
import 'package:vendor_app/features/money/data/subscription_payment.dart';
import 'package:vendor_app/features/money/data/subscription_status.dart';

import 'test_orders.dart';

SalesFigures testFigures({int sales = 72500, int orders = 18, int refunded = 0, int refundedOrders = 0}) =>
    SalesFigures(
      sales: cfa(sales),
      orders: orders,
      averageOrder: cfa(orders == 0 ? 0 : (sales / orders).round()),
      refunded: cfa(refunded),
      refundedOrders: refundedOrders,
      gross: cfa(sales + refunded),
    );

List<DaySales> testDays(List<int> sales) => [
  for (final (index, amount) in sales.indexed)
    DaySales(date: DateTime(2026, 12, 23 + index), sales: cfa(amount), orders: amount ~/ 2500),
];

SalesReport testSales({SalesFigures? current, SalesFigures? previous, List<RankedSales>? locations}) => SalesReport(
  current: current ?? testFigures(),
  previous: previous ?? testFigures(sales: 50000, orders: 12),
  daily: testDays([5000, 0, 10000, 7500, 20000, 25000, 5000]),
  dishes: [
    RankedSales(name: 'Riz au gras', count: 12, sales: cfa(30000)),
    RankedSales(name: 'Tiep', count: 4, sales: cfa(15000)),
  ],
  hourly: const [HourOrders(weekday: 5, hour: 12, orders: 3), HourOrders(weekday: 6, hour: 19, orders: 9)],
  locations: locations ?? [RankedSales(name: 'Badala', count: 18, sales: cfa(72500))],
  delivery: ChannelSales(orders: 11, sales: cfa(42500)),
  table: ChannelSales(orders: 7, sales: cfa(30000)),
);

EarningsReport testEarnings() => EarningsReport(
  current: testFigures(refunded: 7500, refundedOrders: 2),
  previous: testFigures(sales: 0, orders: 0),
  lifetime: testFigures(sales: 900000, orders: 210, refunded: 20000, refundedOrders: 5),
  daily: testDays([5000, 0, 10000]),
  locations: [RankedSales(name: 'Badala', count: 18, sales: cfa(72500))],
);

OrderPayment testPayment(String code, {PaymentStatus status = PaymentStatus.captured}) => OrderPayment(
  id: 'p-$code',
  orderId: 'id-$code',
  orderReference: 'AMS-7K2Q$code',
  status: status,
  charged: cfa(6750),
  share: cfa(5500),
  paidAt: noon.subtract(const Duration(minutes: 5)),
);

Subscription testSubscription({
  SubscriptionStatus status = SubscriptionStatus.current,
  List<SubscriptionPayment>? payments,
}) => Subscription(
  monthlyFee: const MoneyDto(amountMinorUnits: 10000, currency: 'XOF'),
  status: status,
  dueAt: DateTime.utc(2027, 1, 15),
  graceEndsAt: DateTime.utc(2027, 1, 18),
  payments:
      payments ??
      [
        SubscriptionPayment(
          id: 's',
          months: 1,
          amount: cfa(10000),
          periodStart: DateTime.utc(2026, 12, 15),
          periodEnd: DateTime.utc(2027, 1, 15),
          paidAt: DateTime.utc(2026, 12, 14),
          reference: 'OM-123',
        ),
      ],
);
