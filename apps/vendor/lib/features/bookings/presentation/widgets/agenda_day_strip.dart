import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/agenda_day_provider.dart';
import '../providers/agenda_provider.dart';
import '../providers/operating_today_provider.dart';

class AgendaDayStrip extends ConsumerWidget {
  const AgendaDayStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => BookingDayStrip(
    today: ref.watch(operatingTodayProvider),
    selected: ref.watch(agendaDayProvider),
    booked: ref.watch(agendaProvider).valueOrNull?.bookedDays ?? const {},
    onSelected: (day) => ref.read(agendaDayProvider.notifier).state = day,
  );
}
