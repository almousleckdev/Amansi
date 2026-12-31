import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../../restaurant/presentation/screens/opening_hours_screen.dart';
import '../screens/booking_setup_screen.dart';

class BookingsStart extends StatelessWidget {
  const BookingsStart({super.key, required this.location});

  final RestaurantLocation location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    final hoursKnown = location.openingDays.any((day) => day.isOpen);
    return ListView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        Container(
          padding: const EdgeInsets.all(AmansiSpacing.l),
          decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AmansiIcon(AmansiIcons.table, size: 44, color: AmansiColors.accent),
              const SizedBox(height: AmansiSpacing.s),
              Text(
                l10n.bookingsStartTitle,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AmansiColors.surface),
              ),
              const SizedBox(height: AmansiSpacing.s),
              Text(l10n.bookingsStartMessage, style: const TextStyle(fontSize: 14, color: AmansiColors.surface)),
            ],
          ),
        ),
        const SizedBox(height: AmansiSpacing.m),
        AmansiSectionCard(
          title: l10n.toBeginTitle,
          child: Column(
            children: [
              AmansiMenuRow(
                icon: AmansiIcons.time,
                title: l10n.openingHoursTitle,
                subtitle: l10n.openingHoursStep,
                badge: hoursKnown ? AmansiStatusPill(label: l10n.stepDone, tone: AmansiStatusTone.positive) : null,
                onTap: () => open(OpeningHoursScreen(location: location)),
              ),
              AmansiMenuRow(
                icon: AmansiIcons.table,
                title: l10n.yourTablesStep,
                subtitle: l10n.firstTablesHint,
                onTap: () => open(BookingSetupScreen(location: location)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AmansiSpacing.m),
        MutedNote(l10n.noTablesNoBookings),
        const SizedBox(height: AmansiSpacing.m),
        ActionButton(
          label: l10n.addMyTablesAction,
          onPressed: () => open(BookingSetupScreen(location: location)),
        ),
      ],
    );
  }
}
