import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class TakenHours {
  const TakenHours._({required this.hours, required this.from, required this.until});

  static TakenHours? of(List<SlotDto> slots, DateTime now) {
    final coming = [
      for (final slot in slots)
        if (slot.startsAt.isAfter(now)) slot,
    ];
    final first = coming.indexWhere((slot) => !slot.available);
    if (first == -1) return null;
    final nextFree = coming.indexWhere((slot) => slot.available, first);
    final last = nextFree == -1 ? coming.length - 1 : nextFree - 1;
    return TakenHours._(
      hours: [for (final slot in coming) formatOperatingTime(slot.startsAt)],
      from: formatOperatingTime(coming[first].startsAt),
      until: formatOperatingTime(coming[last].startsAt),
    );
  }

  final List<String> hours;
  final String from;
  final String until;
}
