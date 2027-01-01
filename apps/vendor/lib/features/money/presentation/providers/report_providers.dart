import 'period_providers.dart';

final salesReportProviders = periodProviders((money, period) => money.sales(period));

final earningsReportProviders = periodProviders(
  (money, period) async => (earnings: await money.earnings(period), cash: await money.cash(period)),
);

final paymentTotalsProviders = periodProviders((money, period) => money.paymentTotals(period));
