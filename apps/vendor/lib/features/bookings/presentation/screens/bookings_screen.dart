import 'dart:async';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../../restaurant/presentation/providers/current_location_provider.dart';
import '../../../restaurant/presentation/providers/locations_provider.dart';
import '../../../restaurant/presentation/providers/selected_location_id_provider.dart';
import '../../data/booking_setup.dart';
import '../../data/booking_view.dart';
import '../providers/agenda_provider.dart';
import '../providers/booking_setup_provider.dart';
import '../providers/waiting_bookings_provider.dart';
import '../widgets/agenda_view.dart';
import '../widgets/booking_readiness_card.dart';
import '../widgets/bookings_start.dart';
import '../widgets/requests_banner.dart';
import 'add_booking_screen.dart';
import 'booking_list_screen.dart';
import 'booking_setup_screen.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> with PeriodicRefresh {
  @override
  void refreshFromServer() {
    if (!ref.read(appInForegroundProvider)()) return;
    if (ref.exists(agendaProvider)) unawaited(ref.read(agendaProvider.notifier).refreshQuietly());
    unawaited(ref.read(waitingBookingsProvider.notifier).refreshQuietly());
  }

  void _open(Widget screen) => unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)));

  Widget _body(RestaurantLocation? location, BookingSetup? setup, {required bool mustStart}) {
    final locations = ref.watch(locationsProvider).valueOrNull ?? const <RestaurantLocation>[];
    return Column(
      children: [
        if (locations.length > 1)
          FilterChipBar(
            labels: [for (final known in locations) known.name],
            selectedIndex: locations.indexWhere((known) => known.id == location?.id),
            onSelected: (index) => ref.read(selectedLocationIdProvider.notifier).state = locations[index].id,
          ),
        Expanded(
          child: mustStart
              ? BookingsStart(location: location!, setup: setup!)
              : AgendaView(
                  notices: [
                    if (location != null && setup != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, 0),
                        child: BookingReadinessCard(location: location, setup: setup),
                      ),
                    const RequestsBanner(),
                  ],
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    bool can(VendorPermission permission) =>
        ref.watch(vendorAccountProvider.select((account) => account.valueOrNull?.can(permission) ?? false));
    final canManage = can(VendorPermission.locationManage);
    final location = ref.watch(currentLocationProvider);
    final setup = canManage && location != null ? ref.watch(bookingSetupProvider(location.id)).valueOrNull : null;
    final mustStart = location != null && setup != null && setup.tables.isEmpty && location.bookingSeats == 0;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        title: l10n.bookingsTitle,
        actions: [
          AmansiIconButton(
            icon: AmansiIcons.history,
            tooltip: l10n.historyTitle,
            onPressed: () => _open(const BookingListScreen(view: BookingView.history)),
          ),
          if (canManage && location != null)
            AmansiIconButton(
              icon: AmansiIcons.tune,
              tooltip: l10n.bookingSetupTitle,
              onPressed: () => _open(BookingSetupScreen(location: location)),
            ),
        ],
      ),
      body: _body(location, setup, mustStart: mustStart),
      bottomNavigationBar: can(VendorPermission.bookingUpdate) && location != null && !mustStart
          ? BottomActionBar(
              child: ActionButton(
                label: l10n.addBookingAction,
                onPressed: () => _open(AddBookingScreen(locationId: location.id)),
              ),
            )
          : null,
    );
  }
}
