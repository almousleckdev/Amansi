import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../rider_tracking/presentation/rider_step_label.dart';

extension DeliveryStatusLook on DeliveryStatus {
  String label(AppLocalizations l10n) => switch (this) {
    DeliveryStatus.unassigned => l10n.deliverySearchingRider,
    DeliveryStatus.dispatchFailed => l10n.deliveryNoRider,
    DeliveryStatus.delivered => l10n.statusDelivered,
    DeliveryStatus.cancelled => l10n.statusCancelled,
    _ => riderStepLabel(l10n, this),
  };

  AmansiStatusTone get tone => switch (this) {
    DeliveryStatus.delivered => AmansiStatusTone.positive,
    DeliveryStatus.dispatchFailed || DeliveryStatus.cancelled => AmansiStatusTone.negative,
    DeliveryStatus.unassigned => AmansiStatusTone.warning,
    _ => AmansiStatusTone.neutral,
  };
}
