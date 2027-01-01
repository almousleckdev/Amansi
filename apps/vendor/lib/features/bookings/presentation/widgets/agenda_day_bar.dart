import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/agenda_day_provider.dart';
import '../providers/agenda_provider.dart';
import '../providers/operating_today_provider.dart';

class AgendaDayBar extends ConsumerWidget {
  const AgendaDayBar({super.key});

  static const previousKey = Key('agenda_previous_day');
  static const dayKey = Key('agenda_day');
  static const nextKey = Key('agenda_next_day');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final today = ref.watch(operatingTodayProvider);
    final day = ref.watch(agendaDayProvider);
    final booked = ref.watch(agendaProvider).valueOrNull?.nextBookedDayAfter(day);
    final last = today.add(const Duration(days: bookingDaysAhead));
    void open(DateTime chosen) => ref.read(agendaDayProvider.notifier).state = chosen;
    Future<void> choose() async {
      final chosen = await pickBookingDay(context, today: today, selected: day);
      if (chosen != null && context.mounted) open(chosen);
    }

    return ColoredBox(
      color: AmansiColors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: AmansiSpacing.s),
        child: Column(
          children: [
            Row(
              children: [
                AmansiIconButton(
                  key: previousKey,
                  icon: AmansiIcons.chevronLeft,
                  tooltip: l10n.previousDayAction,
                  onPressed: day.isAfter(today) ? () => open(day.subtract(const Duration(days: 1))) : null,
                ),
                Expanded(
                  child: AmansiTappable(
                    key: dayKey,
                    onTap: choose,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AmansiSpacing.xs,
                      children: [
                        const AmansiIcon(AmansiIcons.calendar, size: 20, color: AmansiColors.primary),
                        Flexible(
                          child: Text(
                            strings.wholeDay(day),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const AmansiIcon(AmansiIcons.chevronDown, size: 20, color: AmansiColors.primary),
                      ],
                    ),
                  ),
                ),
                AmansiIconButton(
                  key: nextKey,
                  icon: AmansiIcons.chevronRight,
                  tooltip: l10n.nextDayAction,
                  onPressed: day.isBefore(last) ? () => open(day.add(const Duration(days: 1))) : null,
                ),
              ],
            ),
            if (booked != null)
              AmansiTextButton(
                label: l10n.nextBookedDay(strings.wholeDay(booked).toLowerCase()),
                fontSize: 13,
                onPressed: () => open(booked),
              ),
          ],
        ),
      ),
    );
  }
}
