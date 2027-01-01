import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../data/booking_readiness.dart';
import '../../data/booking_setup.dart';
import '../booking_words.dart';
import '../screens/booking_setup_screen.dart';
import '../screens/client_view_screen.dart';

class BookingReadinessCard extends StatelessWidget {
  const BookingReadinessCard({super.key, required this.location, required this.setup});

  final RestaurantLocation location;
  final BookingSetup setup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readiness = BookingReadiness.of(location, setup);
    final isOpen = readiness == BookingReadiness.open;
    return AmansiSectionCard(
      child: AmansiMenuRow(
        icon: isOpen ? AmansiIcons.done : AmansiIcons.warning,
        title: isOpen ? l10n.customersCanBook : l10n.customersCannotBook,
        subtitle: isOpen ? l10n.tablesSummary(setup.tablesInUse, setup.seatsInUse) : readiness.reason(l10n),
        trailingText: isOpen ? l10n.previewAction : null,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => isOpen ? ClientViewScreen(location: location) : BookingSetupScreen(location: location),
          ),
        ),
      ),
    );
  }
}
