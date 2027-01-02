import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import 'slot_dto.dart';
import 'strings/booking_strings.dart';

class BookingHourRow extends StatelessWidget {
  const BookingHourRow({super.key, required this.slots, required this.selectedStart, required this.onChosen});

  final List<SlotDto> slots;
  final DateTime? selectedStart;
  final ValueChanged<SlotDto> onChosen;

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    final free = slots.where((slot) => slot.available).toList();
    return AmansiPickerRow<SlotDto>(
      icon: AmansiIcons.time,
      label: strings.hourLabel,
      choices: [for (final slot in free) AmansiChoice(value: slot, label: formatOperatingTime(slot.startsAt))],
      selected: free.where((slot) => slot.startsAt == selectedStart).firstOrNull,
      valueLabel: switch (selectedStart) {
        null => null,
        final start => formatOperatingTime(start),
      },
      emptyLabel: free.isEmpty ? strings.fullDay : strings.chooseHour,
      doneLabel: strings.doneLabel,
      onChosen: onChosen,
    );
  }
}
