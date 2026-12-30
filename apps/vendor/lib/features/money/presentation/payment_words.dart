import '../../../l10n/generated/app_localizations.dart';
import '../data/payment_filter.dart';
import '../data/payment_status.dart';

extension PaymentFilterWords on PaymentFilter {
  String label(AppLocalizations l10n) => switch (this) {
    PaymentFilter.all => l10n.allPaymentsFilter,
    PaymentFilter.paid => l10n.paidPaymentsFilter,
    PaymentFilter.refunded => l10n.refundedPaymentsFilter,
  };
}

extension PaymentStatusWords on PaymentStatus {
  String label(AppLocalizations l10n) => switch (this) {
    PaymentStatus.captured => l10n.paymentPaid,
    PaymentStatus.refunded => l10n.paymentRefunded,
    PaymentStatus.refundPending || PaymentStatus.refundFailed => l10n.refundInProgress,
  };
}
