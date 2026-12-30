import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/location_status.dart';
import '../data/opening_day.dart';
import '../data/restaurant_location.dart';
import 'weekday_name.dart';

class OrderingStatusLook {
  const OrderingStatusLook({required this.icon, required this.color, required this.title, required this.message});

  factory OrderingStatusLook.of(AppLocalizations l10n, LocationStatus status) => switch (status) {
    LocationStatus.open => OrderingStatusLook(
      icon: AmansiIcons.storefront,
      color: AmansiColors.messageSuccess,
      title: l10n.orderingOpenTitle,
      message: l10n.orderingOpenMessage,
    ),
    LocationStatus.paused => OrderingStatusLook(
      icon: AmansiIcons.paused,
      color: AmansiColors.messageWarning,
      title: l10n.statusPaused,
      message: l10n.orderingPausedMessage,
    ),
    LocationStatus.closed => OrderingStatusLook(
      icon: AmansiIcons.blocked,
      color: AmansiColors.messageError,
      title: l10n.orderingClosedTitle,
      message: l10n.orderingClosedMessage,
    ),
  };

  factory OrderingStatusLook.now(BuildContext context, RestaurantLocation location, DateTime moment) {
    final l10n = AppLocalizations.of(context);
    final look = OrderingStatusLook.of(l10n, location.status);
    if (!location.online) return look;
    final closing = location.closingTimeAt(moment);
    if (closing != null) {
      return OrderingStatusLook(
        icon: look.icon,
        color: look.color,
        title: look.title,
        message: l10n.orderingClosesAt(OpeningDay.clockLabel(closing)),
      );
    }
    return OrderingStatusLook(
      icon: AmansiIcons.time,
      color: AmansiColors.messageWarning,
      title: l10n.orderingOutsideTitle,
      message: _nextOpening(context, location, moment),
    );
  }

  static String _nextOpening(BuildContext context, RestaurantLocation location, DateTime moment) {
    final l10n = AppLocalizations.of(context);
    final next = location.nextOpeningAfter(moment);
    if (next == null) return l10n.orderingOutsideMessage;
    final time = OpeningDay.clockLabel(next.opensAt);
    return location.opensLaterToday(moment)
        ? l10n.orderingOpensAt(time)
        : l10n.orderingOpensOn(weekdayName(context, next.weekday), time);
  }

  final AmansiIconData icon;
  final Color color;
  final String title;
  final String message;
}
