import 'period_providers.dart';

final salesReportProviders = periodProviders((money, period) => money.sales(period));

final earningsReportProviders = periodProviders((money, period) => money.earnings(period));

final paymentTotalsProviders = periodProviders((money, period) => money.paymentTotals(period));
