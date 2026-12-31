import 'dart:async';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/highlighted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/booking_table.dart';
import '../../data/vendor_booking.dart';
import '../providers/table_choices_provider.dart';
import '../refresh_bookings.dart';
import '../widgets/attendance_card.dart';
import '../widgets/booking_actions.dart';
import '../widgets/booking_client_card.dart';
import '../widgets/booking_dishes_card.dart';
import '../widgets/booking_tables_card.dart';

class BookingDetailsScreen extends ConsumerStatefulWidget {
  const BookingDetailsScreen({super.key, required this.entry});

  final VendorBooking entry;

  @override
  ConsumerState<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends ConsumerState<BookingDetailsScreen> with ApiActionRunner {
  late VendorBooking _entry = widget.entry;
  List<BookingTable>? _chosenTables;

  Future<void> _change(Future<VendorBooking> Function() send) async {
    VendorBooking? changed;
    await run(() async => changed = await send());
    if (!mounted) return;
    if (changed case final changed?) setState(() => _entry = changed);
    ref.invalidate(tableChoicesProvider(_entry.id));
    unawaited(refreshBookings(ref));
  }

  void _choose(List<BookingTable> tables) {
    if (!_entry.isAccepted) {
      setState(() => _chosenTables = tables);
      return;
    }
    final ids = [for (final table in tables) table.id];
    unawaited(_change(() => ref.read(bookingRepositoryProvider).moveTo(_entry.id, ids)));
  }

  List<Widget> _sections(AppLocalizations l10n, DateTime now, bool canAnswer) {
    final booking = _entry.booking;
    const gap = SizedBox(height: AmansiSpacing.m);
    return [
      AmansiSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingSummary(booking: booking, showDishes: false),
            if (booking.note case final note?) HighlightedNote(note: note),
          ],
        ),
      ),
      gap,
      BookingClientCard(entry: _entry),
      gap,
      BookingTablesCard(
        entry: _entry,
        chosen: _chosenTables,
        onChosen: canAnswer && !busy && _entry.mayChangeTableAt(now) ? _choose : null,
      ),
      if (_entry.isAccepted) ...[
        AttendanceCard(
          entry: _entry,
          busy: busy,
          onRecord: canAnswer
              ? (action) => unawaited(_change(() => ref.read(bookingRepositoryProvider).record(_entry.id, action)))
              : null,
        ),
        gap,
      ],
      if (booking.items.isNotEmpty) ...[BookingDishesCard(booking: booking), gap],
      AmansiSectionCard(
        child: Column(
          children: [
            AmansiFactRow(label: l10n.restaurantTabLabel, value: booking.locationName),
            AmansiFactRow(label: l10n.bookingReceivedFact, value: amansiMomentLabel(context, booking.createdAt, now)),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final canAnswer = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
    );
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.bookingTitle),
      body: ListView(padding: const EdgeInsets.all(AmansiSpacing.m), children: _sections(l10n, now, canAnswer)),
      bottomNavigationBar: canAnswer && _entry.isExpectedAt(now)
          ? BottomActionBar(
              child: BookingActions(
                booking: _entry.booking,
                tableIds: _chosenTables?.map((table) => table.id).toList(),
                onDone: () => Navigator.of(context).pop(),
              ),
            )
          : null,
    );
  }
}
