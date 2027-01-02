import 'package:amansi_network/amansi_network.dart';

import 'cash_report.dart';
import 'customer_counts.dart';
import 'earnings_report.dart';
import 'money_repository.dart';
import 'order_payment.dart';
import 'payment_filter.dart';
import 'payment_totals.dart';
import 'report_period.dart';
import 'sales_report.dart';
import 'subscription.dart';

class ApiMoneyRepository implements MoneyRepository {
  const ApiMoneyRepository(this._client);

  static final _root = ApiActor.vendor.apiRoot;
  static final _payments = '$_root/finance/transactions';

  final ApiClient _client;

  Future<Map<String, dynamic>> _read(String path, [Map<String, dynamic>? query]) async =>
      (await _client.get(path, queryParameters: query)).data as Map<String, dynamic>;

  @override
  Future<SalesReport> sales(ReportPeriod period) async =>
      SalesReport.fromJson(await _read('$_root/analytics/sales', period.toQuery()));

  @override
  Future<CustomerCounts> customers(ReportPeriod period) async => CustomerCounts.fromJson(
    (await _read('$_root/analytics/customers', period.toQuery()))['current'] as Map<String, dynamic>,
  );

  @override
  Future<EarningsReport> earnings(ReportPeriod period) async =>
      EarningsReport.fromJson(await _read('$_root/finance/earnings', period.toQuery()));

  @override
  Future<CashReport> cash(ReportPeriod period) async =>
      CashReport.fromJson(await _read('$_root/finance/cash', period.toQuery()));

  @override
  Future<ApiPage<OrderPayment>> orderPayments(
    PaymentFilter filter,
    ReportPeriod period, {
    required int page,
    required int size,
  }) async {
    final answer = await _read(_payments, {
      ...period.toQuery(),
      if (filter.statuses.isNotEmpty) 'status': filter.statuses.map((status) => status.apiName).join(','),
      'page': page,
      'size': size,
    });
    final currency = answer['currency'] as String;
    return ApiPage.fromJson(answer, (item) => OrderPayment.fromJson(item, currency));
  }

  @override
  Future<PaymentTotals> paymentTotals(ReportPeriod period) async {
    final answer = await _read(_payments, {...period.toQuery(), 'size': 1});
    return PaymentTotals.fromJson(answer['totals'] as Map<String, dynamic>, answer['currency'] as String);
  }

  @override
  Future<Subscription> subscription() async => Subscription.fromJson(await _read('$_root/subscription'));
}
