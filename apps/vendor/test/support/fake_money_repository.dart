import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/money/data/cash_report.dart';
import 'package:vendor_app/features/money/data/customer_counts.dart';
import 'package:vendor_app/features/money/data/earnings_report.dart';
import 'package:vendor_app/features/money/data/money_repository.dart';
import 'package:vendor_app/features/money/data/order_payment.dart';
import 'package:vendor_app/features/money/data/payment_filter.dart';
import 'package:vendor_app/features/money/data/payment_totals.dart';
import 'package:vendor_app/features/money/data/report_period.dart';
import 'package:vendor_app/features/money/data/sales_report.dart';
import 'package:vendor_app/features/money/data/subscription.dart';

import 'test_money.dart';
import 'test_orders.dart';

class FakeMoneyRepository implements MoneyRepository {
  SalesReport salesReport = testSales();
  EarningsReport earningsReport = testEarnings();
  CashReport cashReport = CashReport(
    kept: cfa(0),
    reversed: cfa(0),
    collections: 0,
    leftUnpaid: cfa(0),
    visitsLeftUnpaid: 0,
  );
  List<OrderPayment> payments = [];
  Subscription currentSubscription = testSubscription();
  ApiException? failure;
  final List<ReportPeriod> salesPeriods = [];
  int subscriptionReads = 0;

  Future<T> _answer<T>(T Function() answer) async {
    if (failure case final failure?) throw failure;
    return answer();
  }

  @override
  Future<SalesReport> sales(ReportPeriod period) {
    salesPeriods.add(period);
    return _answer(() => salesReport);
  }

  CustomerCounts customerCounts = const CustomerCounts(firstTime: 5, returning: 9);

  @override
  Future<CustomerCounts> customers(ReportPeriod period) => _answer(() => customerCounts);

  @override
  Future<EarningsReport> earnings(ReportPeriod period) => _answer(() => earningsReport);

  @override
  Future<CashReport> cash(ReportPeriod period) => _answer(() => cashReport);

  @override
  Future<ApiPage<OrderPayment>> orderPayments(
    PaymentFilter filter,
    ReportPeriod period, {
    required int page,
    required int size,
  }) => _answer(() {
    final found = payments.where((p) => filter.statuses.isEmpty || filter.statuses.contains(p.status)).toList();
    return ApiPage(items: found.skip(page * size).take(size).toList(), page: page, size: size, total: found.length);
  });

  @override
  Future<PaymentTotals> paymentTotals(ReportPeriod period) => _answer(
    () => PaymentTotals(collected: cfa(13500), collectedCount: 2, refunded: cfa(6750), refundedCount: 1, inProgress: 1),
  );

  @override
  Future<Subscription> subscription() {
    subscriptionReads++;
    return _answer(() => currentSubscription);
  }
}
