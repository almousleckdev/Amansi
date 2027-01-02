import 'package:amansi_network/amansi_network.dart';

import 'cash_report.dart';
import 'customer_counts.dart';
import 'earnings_report.dart';
import 'order_payment.dart';
import 'payment_filter.dart';
import 'payment_totals.dart';
import 'report_period.dart';
import 'sales_report.dart';
import 'subscription.dart';

abstract interface class MoneyRepository {
  Future<SalesReport> sales(ReportPeriod period);

  Future<CustomerCounts> customers(ReportPeriod period);

  Future<EarningsReport> earnings(ReportPeriod period);

  Future<CashReport> cash(ReportPeriod period);

  Future<ApiPage<OrderPayment>> orderPayments(
    PaymentFilter filter,
    ReportPeriod period, {
    required int page,
    required int size,
  });

  Future<PaymentTotals> paymentTotals(ReportPeriod period);

  Future<Subscription> subscription();
}
