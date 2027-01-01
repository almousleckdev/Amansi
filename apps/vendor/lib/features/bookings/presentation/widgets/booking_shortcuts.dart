import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../data/booking_view.dart';
import '../screens/booking_list_screen.dart';
import '../screens/booking_setup_screen.dart';
import '../screens/dining_tables_screen.dart';

class BookingShortcuts extends StatelessWidget {
  const BookingShortcuts({super.key, required this.managed});

  final RestaurantLocation? managed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    return AmansiFeatureSection(
      title: l10n.manageBookingsTitle,
      tiles: [
        if (managed case final location?) ...[
          AmansiFeatureTile(
            icon: AmansiIcons.qrCode,
            label: l10n.tablesAndCodesTitle,
            onTap: () => open(DiningTablesScreen(locationId: location.id)),
          ),
          AmansiFeatureTile(
            icon: AmansiIcons.tune,
            label: l10n.bookingSettingsTile,
            onTap: () => open(BookingSetupScreen(location: location)),
          ),
        ],
        AmansiFeatureTile(
          icon: AmansiIcons.history,
          label: l10n.historyTitle,
          onTap: () => open(const BookingListScreen(view: BookingView.history)),
        ),
      ],
    );
  }
}
