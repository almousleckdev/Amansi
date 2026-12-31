import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../bookings/presentation/screens/booking_setup_screen.dart';
import '../../data/location_status.dart';
import '../../data/opening_day.dart';
import '../../data/restaurant_location.dart';
import '../screens/edit_address_screen.dart';
import '../screens/opening_hours_screen.dart';

class LocationCard extends StatelessWidget {
  const LocationCard({super.key, required this.location, required this.canChange, required this.today});

  final RestaurantLocation location;
  final bool canChange;
  final DateTime today;

  String _hoursOn(DateTime day, AppLocalizations l10n) {
    final hours = location.openingDays.firstWhere((known) => known.weekday == day.weekday);
    return hours.isOpen
        ? '${OpeningDay.clockLabel(hours.opensAt)} – ${OpeningDay.clockLabel(hours.closesAt)}'
        : l10n.closedDayLabel;
  }

  Widget _status(AppLocalizations l10n) => switch (location.status) {
    LocationStatus.open => AmansiStatusPill(label: l10n.statusOnline, tone: AmansiStatusTone.positive),
    LocationStatus.paused => AmansiStatusPill(label: l10n.statusPaused, tone: AmansiStatusTone.warning),
    LocationStatus.closed => AmansiStatusPill(label: l10n.statusOffline, tone: AmansiStatusTone.negative),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = location.address;
    void open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    return AmansiSectionCard(
      title: location.name,
      subtitle: '${address.address}, ${address.city}',
      trailing: _status(l10n),
      child: canChange
          ? Column(
              children: [
                AmansiMenuRow(
                  icon: AmansiIcons.edit,
                  title: l10n.editAddressAction,
                  onTap: () => open(EditAddressScreen(location: location)),
                ),
                AmansiMenuRow(
                  icon: AmansiIcons.time,
                  title: l10n.hoursTitle,
                  onTap: () => open(OpeningHoursScreen(location: location)),
                ),
                AmansiMenuRow(
                  icon: AmansiIcons.table,
                  title: l10n.tablesAndRulesTitle,
                  onTap: () => open(BookingSetupScreen(location: location)),
                ),
              ],
            )
          : AmansiFactRow(label: l10n.todayTitle, value: _hoursOn(today, l10n)),
    );
  }
}
