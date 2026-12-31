import 'dart:async';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../core/widgets/page_tabs.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../../restaurant/presentation/providers/current_location_provider.dart';
import '../../../restaurant/presentation/providers/locations_provider.dart';
import '../../../restaurant/presentation/providers/selected_location_id_provider.dart';
import '../booking_tab.dart';
import '../providers/agenda_provider.dart';
import '../providers/booking_list_providers.dart';
import '../providers/booking_setup_provider.dart';
import '../providers/waiting_bookings_provider.dart';
import '../widgets/agenda_view.dart';
import '../widgets/booking_list_view.dart';
import '../widgets/bookings_start.dart';
import 'add_booking_screen.dart';
import 'booking_setup_screen.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key, this.initialTab = BookingTab.requests});

  final BookingTab initialTab;

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> with PeriodicRefresh {
  late BookingTab _tab = widget.initialTab;

  @override
  void refreshFromServer() {
    if (!ref.read(appInForegroundProvider)()) return;
    if (_tab.view case final view?) {
      unawaited(ref.read(bookingListProviders[view]!.notifier).refreshUnlessScrolled());
    } else if (ref.exists(agendaProvider)) {
      unawaited(ref.read(agendaProvider.notifier).refreshQuietly());
    }
    unawaited(ref.read(waitingBookingsProvider.notifier).refreshQuietly());
  }

  bool _mustStart(RestaurantLocation? location, bool canManage) {
    if (location == null || !canManage || location.bookingSeats > 0) return false;
    final setup = ref.watch(bookingSetupProvider(location.id)).valueOrNull;
    return setup != null && setup.tables.isEmpty;
  }

  Future<void> _addBooking(RestaurantLocation location) async {
    final added = await Navigator.of(
      context,
    ).push(MaterialPageRoute<bool>(builder: (_) => AddBookingScreen(locationId: location.id)));
    if (added == true && mounted) setState(() => _tab = BookingTab.agenda);
  }

  Widget _agenda(List<RestaurantLocation> locations, RestaurantLocation? location, bool mustStart) => Column(
    children: [
      if (locations.length > 1)
        FilterChipBar(
          labels: [for (final known in locations) known.name],
          selectedIndex: locations.indexWhere((known) => known.id == location?.id),
          onSelected: (index) => ref.read(selectedLocationIdProvider.notifier).state = locations[index].id,
        ),
      Expanded(child: mustStart ? BookingsStart(location: location!) : const AgendaView()),
    ],
  );

  Widget _tabs(AppLocalizations l10n, Widget child) => Column(
    children: [
      PageTabs(
        labels: [for (final tab in BookingTab.values) tab.label(l10n)],
        badgeCounts: {BookingTab.requests.index: ref.watch(waitingBookingsProvider).valueOrNull ?? 0},
        selectedIndex: _tab.index,
        onChanged: (index) => setState(() => _tab = BookingTab.values[index]),
      ),
      Expanded(child: child),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    bool can(VendorPermission permission) =>
        ref.watch(vendorAccountProvider.select((account) => account.valueOrNull?.can(permission) ?? false));
    final canManage = can(VendorPermission.locationManage);
    final canAnswer = can(VendorPermission.bookingUpdate);
    final locations = ref.watch(locationsProvider).valueOrNull ?? const [];
    final location = ref.watch(currentLocationProvider);
    final mustStart = _mustStart(location, canManage);
    final body = switch (_tab.view) {
      _ when mustStart && locations.length == 1 => BookingsStart(location: location!),
      final view? => _tabs(l10n, BookingListView(key: ValueKey(view), view: view, canAnswer: canAnswer)),
      null => _tabs(l10n, _agenda(locations, location, mustStart)),
    };
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        title: l10n.bookingsTitle,
        actions: [
          if (canAnswer && location != null && !mustStart)
            AmansiIconButton(
              icon: AmansiIcons.add,
              tooltip: l10n.addBookingAction,
              onPressed: () => unawaited(_addBooking(location)),
            ),
          if (canManage && location != null)
            AmansiIconButton(
              icon: AmansiIcons.tune,
              tooltip: l10n.tablesAndRulesTitle,
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => BookingSetupScreen(location: location))),
            ),
        ],
      ),
      body: body,
    );
  }
}
