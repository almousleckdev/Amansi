import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../../restaurant/presentation/screens/opening_hours_screen.dart';
import '../../data/booking_setup.dart';
import '../booking_words.dart';
import '../screens/booking_rules_screen.dart';
import '../screens/dining_tables_screen.dart';
import 'answer_request_card.dart';

class BookingsStart extends StatelessWidget {
  const BookingsStart({super.key, required this.location, required this.setup, required this.shortcuts});

  final RestaurantLocation location;
  final BookingSetup setup;
  final Widget shortcuts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    final done = AmansiStatusPill(label: l10n.stepDone, tone: AmansiStatusTone.positive);
    final hoursKnown = location.hasOpeningHours;
    return ListView(
      children: [
        const AnswerRequestCard(),
        Padding(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          child: Column(
            spacing: AmansiSpacing.m,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AmansiSpacing.l),
                decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AmansiSpacing.s,
                  children: [
                    const AmansiIcon(AmansiIcons.table, size: 40, color: AmansiColors.accent),
                    Text(
                      l10n.stepsLeft(hoursKnown ? 1 : 2),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AmansiColors.surface),
                    ),
                    Text(
                      l10n.customersCannotBookYet,
                      style: const TextStyle(fontSize: 14, color: AmansiColors.surface),
                    ),
                  ],
                ),
              ),
              AmansiSectionCard(
                child: Column(
                  children: [
                    AmansiMenuRow(
                      icon: AmansiIcons.time,
                      title: l10n.yourHoursStep,
                      subtitle: l10n.daysOpenSummary(location.daysOpen),
                      badge: hoursKnown ? done : null,
                      onTap: () => open(OpeningHoursScreen(location: location)),
                    ),
                    AmansiMenuRow(
                      icon: AmansiIcons.table,
                      title: l10n.yourTablesStep,
                      subtitle: l10n.firstTablesHint,
                      onTap: () => open(DiningTablesScreen(locationId: location.id)),
                    ),
                    AmansiMenuRow(
                      icon: AmansiIcons.waiting,
                      title: l10n.bookingRulesTitle,
                      subtitle: setup.settings.summary(l10n),
                      badge: done,
                      onTap: () => open(BookingRulesScreen(locationId: location.id)),
                    ),
                  ],
                ),
              ),
              shortcuts,
              AmansiSectionCard(
                title: l10n.whatCustomersSeeTitle,
                child: Text('« ${BookingStrings.of(context).notTakingBookings} »'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
