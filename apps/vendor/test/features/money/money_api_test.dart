import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/money/data/api_money_repository.dart';
import 'package:vendor_app/features/money/data/payment_filter.dart';
import 'package:vendor_app/features/money/data/payment_status.dart';
import 'package:vendor_app/features/money/data/report_period.dart';
import 'package:vendor_app/features/money/data/subscription_status.dart';

import '../../support/test_orders.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiMoneyRepository money;
  const period = ReportPeriod(from: '2026-12-01', to: '2026-12-29');
  const figures = {
    'orders': 18,
    'foodSales': 72500,
    'averageOrder': 4028,
    'refundedOrders': 2,
    'refundedFoodSales': 7500,
    'grossFoodSales': 80000,
    'total': 99000,
  };
  const day = {'date': '2026-12-29', 'orders': 3, 'foodSales': 9000};
  const location = {'id': 'l', 'name': 'Badala', 'orders': 18, 'foodSales': 72500};

  setUp(() {
    server = RecordingHttpAdapter();
    money = ApiMoneyRepository(server.client);
  });

  test('sales are read for the asked days', () async {
    server.nextResponse = {
      'currency': 'XOF',
      'current': figures,
      'previous': figures,
      'daily': [day],
      'topProducts': [
        {'name': 'Tiep', 'quantity': 4, 'foodSales': 15000},
      ],
      'hourly': [
        {'weekday': 6, 'hour': 19, 'orders': 9},
        {'weekday': 7, 'hour': 12, 'orders': 0},
      ],
      'locations': [location],
      'delivery': {'orders': 11, 'foodSales': 42500},
      'table': {'orders': 7, 'foodSales': 30000},
    };
    final report = await money.sales(period);

    expect(server.path, '/api/v1/vendor/analytics/sales');
    expect(server.queryParameters, {'from': '2026-12-01', 'to': '2026-12-29'});
    final current = report.current;
    expect((current.sales, current.orders, current.averageOrder), (cfa(72500), 18, cfa(4028)));
    expect((current.refunded, current.refundedOrders, current.gross), (cfa(7500), 2, cfa(80000)));
    expect((report.daily.single.date.day, report.daily.single.sales), (29, cfa(9000)));
    expect((report.dishes.single.name, report.dishes.single.count), ('Tiep', 4));
    expect((report.locations.single.name, report.locations.single.count), ('Badala', 18));
    expect((report.busiestHour!.weekday, report.busiestHour!.hour), (6, 19));
    expect((report.delivery.orders, report.delivery.sales), (11, cfa(42500)));
    expect((report.table.orders, report.table.sales), (7, cfa(30000)));
  });

  test('new and returning customers are counted for the asked days', () async {
    server.nextResponse = {
      'current': {'unique': 14, 'newCustomers': 5, 'returning': 9},
    };
    final customers = await money.customers(period);

    expect(server.path, '/api/v1/vendor/analytics/customers');
    expect(server.queryParameters, {'from': '2026-12-01', 'to': '2026-12-29'});
    expect((customers.firstTime, customers.returning), (5, 9));
  });

  test('earnings add everything since the restaurant joined', () async {
    server.nextResponse = {
      'currency': 'XOF',
      'current': figures,
      'previous': figures,
      'lifetime': {...figures, 'foodSales': 900000},
      'daily': [day],
      'locations': [location],
    };
    final report = await money.earnings(period);

    expect(server.path, '/api/v1/vendor/finance/earnings');
    expect(report.lifetime.sales, cfa(900000));
  });

  test('payments are filtered by status, and the totals are read apart', () async {
    server.nextResponse = {
      'currency': 'XOF',
      'totals': {
        'collectedCount': 2,
        'collectedAmount': 13500,
        'refundedCount': 1,
        'refundedAmount': 6750,
        'refundsPending': 1,
        'refundsFailed': 1,
      },
      'items': [
        {
          'paymentId': 'p',
          'orderId': 'o',
          'orderReference': null,
          'status': 'REFUND_FAILED',
          'charged': 6750,
          'restaurantShare': 5500,
          'createdAt': '2026-12-29T11:00:00Z',
          'capturedAt': '2026-12-29T11:05:00Z',
        },
      ],
      'page': 0,
      'size': 20,
      'total': 1,
    };
    final page = await money.orderPayments(PaymentFilter.refunded, period, page: 0, size: 20);

    expect(server.path, '/api/v1/vendor/finance/transactions');
    expect(server.queryParameters, {
      'from': '2026-12-01',
      'to': '2026-12-29',
      'status': 'REFUNDED,REFUND_PENDING,REFUND_FAILED',
      'page': 0,
      'size': 20,
    });
    final payment = page.items.single;
    expect((payment.status, payment.charged, payment.share), (PaymentStatus.refundFailed, cfa(6750), cfa(5500)));
    expect((payment.orderReference, payment.paidAt), (null, DateTime.utc(2026, 12, 29, 11, 5)));

    final totals = await money.paymentTotals(period);
    expect((totals.collected, totals.refunded, totals.inProgress), (cfa(13500), cfa(6750), 2));

    await money.orderPayments(PaymentFilter.all, period, page: 1, size: 20);
    expect(server.queryParameters!.containsKey('status'), isFalse);
  });

  test('the subscription comes with its payments', () async {
    server.nextResponse = {
      'subscription': {
        'monthlyFee': 10000,
        'currency': 'XOF',
        'dueAt': '2027-01-15T00:00:00Z',
        'graceEndsAt': '2027-01-18T00:00:00Z',
        'status': 'GRACE',
      },
      'payments': [
        {
          'id': 's',
          'months': 2,
          'amount': 20000,
          'currency': 'XOF',
          'periodStart': '2026-11-15T00:00:00Z',
          'periodEnd': '2027-01-15T00:00:00Z',
          'paidAt': '2026-11-14T00:00:00Z',
          'reference': 'OM-1',
        },
      ],
    };
    final subscription = await money.subscription();

    expect(server.path, '/api/v1/vendor/subscription');
    expect((subscription.monthlyFee, subscription.status), (cfa(10000), SubscriptionStatus.grace));
    expect((subscription.payments.single.months, subscription.payments.single.amount), (2, cfa(20000)));
  });
}
