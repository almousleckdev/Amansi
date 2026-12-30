import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../l10n/generated/app_localizations.dart';

String deliveryActionLabel(AppLocalizations l10n, DeliveryStatus status) => switch (status) {
  DeliveryStatus.assigned => l10n.startToRestaurantAction,
  DeliveryStatus.enRouteToVendor => l10n.arrivedAtRestaurantAction,
  DeliveryStatus.arrivedAtVendor => l10n.orderPickedUpAction,
  DeliveryStatus.pickedUp => l10n.startToCustomerAction,
  DeliveryStatus.enRouteToCustomer => l10n.arrivedAtCustomerAction,
  DeliveryStatus.arrivedAtCustomer => l10n.completeDeliveryAction,
  DeliveryStatus.unassigned ||
  DeliveryStatus.delivered ||
  DeliveryStatus.dispatchFailed ||
  DeliveryStatus.cancelled => '',
};
