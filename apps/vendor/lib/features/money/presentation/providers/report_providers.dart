import '../../../../core/providers/network_providers.dart';
import 'period_providers.dart';

final salesReportProviders = periodProviders((ref, period) async {
  final money = ref.read(moneyRepositoryProvider);
  final (sales, customers) = await (money.sales(period), money.customers(period)).wait;
  return (sales: sales, customers: customers);
});

final earningsReportProviders = periodProviders((ref, period) async {
  final money = ref.read(moneyRepositoryProvider);
  return (earnings: await money.earnings(period), cash: await money.cash(period));
});

final paymentTotalsProviders = periodProviders(
  (ref, period) => ref.read(moneyRepositoryProvider).paymentTotals(period),
);
