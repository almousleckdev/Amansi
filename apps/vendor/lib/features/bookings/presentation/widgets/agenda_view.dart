import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_agenda.dart';
import '../providers/agenda_provider.dart';
import '../refresh_bookings.dart';
import 'agenda_booking_row.dart';
import 'agenda_day_bar.dart';
import 'busy_hours_card.dart';

class AgendaView extends ConsumerWidget {
  const AgendaView({super.key, required this.notices});

  final List<Widget> notices;

  List<Widget> _day(BuildContext context, BookingAgenda? agenda) {
    final l10n = AppLocalizations.of(context);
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
      AmansiSectionCard(
        child: AmansiFactTiles(
          facts: [
            AmansiFact(label: l10n.bookingsTitle, value: '${agenda.bookings.length}'),
            AmansiFact(label: BookingStrings.of(context).guestsLabel, value: '${agenda.guests}'),
            if (agenda.tables > 0) AmansiFact(label: l10n.freeTablesLabel, value: '${agenda.freeTables}'),
          ],
        ),
      ),
      const SizedBox(height: AmansiSpacing.m),
      for (final (title, bookings) in [(l10n.middayTitle, agenda.midday), (l10n.eveningTitle, agenda.evening)])
        if (bookings.isNotEmpty) ...[
          AmansiSectionCard(
            title: title,
            trailing: Text(
              l10n.bookingsCount(bookings.length),
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
            child: Column(
              children: [
                for (final (index, entry) in bookings.indexed) ...[
                  if (index > 0) const AmansiDivider(),
                  AgendaBookingRow(key: ValueKey(entry.id), entry: entry),
                ],
              ],
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
        ],
      BusyHoursCard(hours: agenda.hours, seats: agenda.seats),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AmansiRefreshableList(
    onRefresh: () => refreshBookings(ref),
    children: [
      const AgendaDayBar(),
      ...notices,
      Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: ref
            .watch(agendaProvider)
            .when(
              loading: () => const ShimmerCard(),
              error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(agendaProvider)),
              data: (agenda) => Column(
                children: [
                  if (agenda != null && agenda.waiting > 0)
                    AmansiNote(
                      icon: AmansiIcons.guests,
                      message: AppLocalizations.of(context).waitingForTable(agenda.waiting),
                      margin: const EdgeInsets.only(bottom: AmansiSpacing.m),
                    ),
                  ..._day(context, agenda),
                ],
              ),
            ),
      ),
    ],
  );
}
