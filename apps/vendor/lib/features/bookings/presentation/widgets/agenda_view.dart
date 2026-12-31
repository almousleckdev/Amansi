import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_agenda.dart';
import '../providers/agenda_provider.dart';
import '../refresh_bookings.dart';
import 'agenda_booking_row.dart';
import 'agenda_day_strip.dart';
import 'busy_hours_card.dart';

class AgendaView extends ConsumerWidget {
  const AgendaView({super.key});

  List<Widget> _day(AppLocalizations l10n, BookingAgenda? agenda) {
    if (agenda == null || agenda.bookings.isEmpty) {
      return [
        AmansiEmptyState(
          icon: AmansiIcons.calendar,
          title: l10n.noBookingThatDayTitle,
          message: l10n.noBookingThatDayMessage,
        ),
      ];
    }
    return [
      BusyHoursCard(hours: agenda.hours, seats: agenda.seats),
      const SizedBox(height: AmansiSpacing.m),
      AmansiSectionCard(
        child: Column(
          children: [
            for (final (index, entry) in agenda.bookings.indexed) ...[
              if (index > 0) const AmansiDivider(),
              AgendaBookingRow(key: ValueKey(entry.id), entry: entry),
            ],
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const AgendaDayStrip(),
        Expanded(
          child: ref
              .watch(agendaProvider)
              .when(
                loading: () => const ShimmerListView(),
                error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(agendaProvider)),
                data: (agenda) => AmansiRefreshableList(
                  onRefresh: () => refreshBookings(ref),
                  padding: const EdgeInsets.all(AmansiSpacing.m),
                  children: _day(l10n, agenda),
                ),
              ),
        ),
      ],
    );
  }
}
