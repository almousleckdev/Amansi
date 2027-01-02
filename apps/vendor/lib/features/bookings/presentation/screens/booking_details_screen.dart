import 'dart:async';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/vendor_booking.dart';
import '../providers/table_choices_provider.dart';
import '../refresh_bookings.dart';
import '../../data/table_choice.dart';
import '../attendance_words.dart';
import '../table_words.dart';
import '../widgets/attendance_actions.dart';
import '../widgets/booking_actions.dart';
import '../widgets/table_choice_sheet.dart';
import '../widgets/booking_client_card.dart';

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

  Future<void> _chooseTables(List<TableChoice> choices, List<BookingTable> current) async {
    final pick = await TableChoiceSheet.show(
      context,
      choices: choices,
      current: current,
      guests: _entry.booking.partySize,
      guestIsTold: _entry.isAccepted && !_entry.booking.addedByRestaurant,
    );
    if (pick == null || !mounted) return;
    if (_entry.isAccepted) {
      await _change(() => ref.read(bookingRepositoryProvider).moveTo(_entry.id, pick.ids, message: pick.word));
    } else {
      setState(() => _chosenTables = pick.tables);
    }
  }

  List<Widget> _sections(AppLocalizations l10n, DateTime now, {required bool canAnswer}) {
    final booking = _entry.booking;
    final tables = _tables;
    final choices = canAnswer && !busy && _entry.mayChangeTableAt(now)
        ? ref.watch(tableChoicesProvider(_entry.id)).valueOrNull ?? const <TableChoice>[]
        : const <TableChoice>[];
    return [
      BookingClientCard(
        entry: _entry,
        tables: tables,
        now: now,
        onChangeTable: choices.isEmpty ? null : () => unawaited(_chooseTables(choices, tables)),
      ),
      if (booking.note case final note?) AmansiNote(message: note),
      if (booking.reason case final reason?)
        Text(BookingStrings.of(context).reason(reason), style: const TextStyle(color: AmansiColors.danger)),
      if (booking.extras.isNotEmpty) BookingExtrasCard(extras: booking.extras),
      if (booking.items.isNotEmpty)
        BookingDishesCard(
          title: l10n.dishesToPrepare(formatOperatingTime(booking.startsAt)),
          subtitle: l10n.nothingPaidNotice,
          lines: [for (final item in booking.items) BookingDishLine(item: item)],
          total: booking.estimatedTotal.format(l10n.localeName),
          totalLabel: l10n.collectOnSite,
        ),
      AmansiSectionCard(
        child: Column(
          children: [
            AmansiFactRow(label: l10n.restaurantTabLabel, value: booking.locationName),
            AmansiFactRow(label: l10n.bookingReceivedFact, value: amansiMomentLabel(context, booking.createdAt, now)),
          ],
        ),
      ),
      if (_entry.isAccepted && _entry.attendanceActions.isEmpty)
        Text(
          _entry.attendance == null ? l10n.attendanceLater : l10n.attendanceClosed,
          style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
        ),
      if (canAnswer && _entry.isAccepted && _entry.isExpectedAt(now))
        BookingActions(booking: booking, onDone: () => Navigator.of(context).pop()),
    ];
  }

  List<BookingTable> get _tables =>
      _chosenTables ??
      (_entry.isAccepted
          ? _entry.tables
          : ref.watch(tableChoicesProvider(_entry.id)).valueOrNull?.proposed ?? const []);

  Widget? _actions(DateTime now) {
    if (_entry.isAccepted && _entry.attendanceActions.isNotEmpty) {
      return AttendanceActions(
        actions: _entry.attendanceActions,
        busy: busy,
        onRecord: (action) => unawaited(_change(() => ref.read(bookingRepositoryProvider).record(_entry.id, action))),
      );
    }
    if (_entry.isAccepted || !_entry.isExpectedAt(now)) return null;
    return BookingActions(booking: _entry.booking, tables: _tables, onDone: () => Navigator.of(context).pop());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final canAnswer = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.bookingUpdate) ?? false),
    );
    final actions = canAnswer ? _actions(now) : null;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        title: l10n.bookingTitle,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AmansiSpacing.m),
            child: _entry.isAccepted
                ? AmansiStatusPill(label: _entry.attendanceLabel(l10n), tone: _entry.attendanceTone)
                : BookingStatusPill(booking: _entry.booking),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          for (final section in _sections(l10n, now, canAnswer: canAnswer))
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
              child: section,
            ),
        ],
      ),
      bottomNavigationBar: actions == null ? null : AmansiBottomBar(child: actions),
    );
  }
}
