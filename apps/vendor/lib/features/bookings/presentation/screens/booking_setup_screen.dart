import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../../restaurant/presentation/providers/location_provider.dart';
import '../../../restaurant/presentation/screens/opening_hours_screen.dart';
import '../../data/booking_readiness.dart';
import '../booking_words.dart';
import '../providers/booking_setup_provider.dart';
import '../providers/extra_offers_provider.dart';
import '../widgets/accept_bookings_card.dart';
import '../widgets/booking_setup_loader.dart';
import 'booking_rules_screen.dart';
import 'client_view_screen.dart';
import 'dining_tables_screen.dart';
import 'extra_offers_screen.dart';

class BookingSetupScreen extends ConsumerStatefulWidget {
  const BookingSetupScreen({super.key, required this.location});

  final RestaurantLocation location;

  @override
  ConsumerState<BookingSetupScreen> createState() => _BookingSetupScreenState();
}

class _BookingSetupScreenState extends ConsumerState<BookingSetupScreen> with ApiActionRunner {
  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(locationProvider(widget.location.id)) ?? widget.location;
    const gap = SizedBox(height: AmansiSpacing.m);
    return BookingSetupLoader(
      title: l10n.bookingSetupTitle,
      locationId: location.id,
      saving: busy,
      builder: (setup) => [
        AcceptBookingsCard(
          accepts: setup.settings.acceptsBookings,
          readiness: BookingReadiness.of(location, setup),
          onChanged: (accepts) => run(
            () => ref
                .read(bookingSetupProvider(location.id).notifier)
                .changeSettings(setup.settings.copyWith(acceptsBookings: accepts)),
          ),
        ),
        gap,
        ActionButton.secondary(
          label: l10n.seeAsCustomerAction,
          onPressed: () => _open(ClientViewScreen(location: location)),
        ),
        gap,
        AmansiSectionCard(
          child: Column(
            children: [
              AmansiMenuRow(
                icon: AmansiIcons.table,
                title: l10n.tablesAndCodesTitle,
                subtitle: l10n.tablesSummary(setup.tablesInUse, setup.seatsInUse),
                onTap: () => _open(DiningTablesScreen(locationId: location.id)),
              ),
              AmansiMenuRow(
                icon: AmansiIcons.time,
                title: l10n.bookableHoursTitle,
                subtitle: l10n.daysOpenSummary(location.daysOpen),
                onTap: () => _open(OpeningHoursScreen(location: location)),
              ),
              AmansiMenuRow(
                icon: AmansiIcons.waiting,
                title: l10n.bookingRulesTitle,
                subtitle: setup.settings.summary(l10n),
                onTap: () => _open(BookingRulesScreen(locationId: location.id)),
              ),
              AmansiMenuRow(
                icon: AmansiIcons.celebration,
                title: l10n.extrasTitle,
                subtitle: switch (ref.watch(extraOffersProvider(location.id)).valueOrNull) {
                  final extras? => l10n.extrasSummary(extras.length),
                  null => null,
                },
                onTap: () => _open(ExtraOffersScreen(locationId: location.id)),
              ),
            ],
          ),
        ),
        gap,
        MutedNote(l10n.savedAtOnceNote),
      ],
    );
  }
}
