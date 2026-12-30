import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../l10n/generated/app_localizations.dart';

String riderStepLabel(AppLocalizations l10n, DeliveryStatus status) => switch (status) {
  DeliveryStatus.arrivedAtVendor => l10n.riderAtRestaurant,
  DeliveryStatus.pickedUp || DeliveryStatus.enRouteToCustomer => l10n.riderOnTheWay,
  DeliveryStatus.arrivedAtCustomer => l10n.riderAtCustomer,
  _ => l10n.riderComing,
};
