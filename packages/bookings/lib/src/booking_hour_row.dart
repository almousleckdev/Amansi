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

  Future<void> _choose(BuildContext context, List<SlotDto> free) async {
    final strings = BookingStrings.of(context);
    final slot = await showAmansiListPicker(
      context: context,
      title: strings.hourLabel,
      choices: [for (final slot in free) AmansiChoice(value: slot, label: formatOperatingTime(slot.startsAt))],
      selected: free.where((slot) => slot.startsAt == selectedStart).firstOrNull,
      doneLabel: strings.doneLabel,
    );
    if (slot != null && context.mounted) onChosen(slot);
  }

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    final free = slots.where((slot) => slot.available).toList();
    final isFull = free.isEmpty;
    return AmansiDetailRow(
      icon: AmansiIcons.time,
      label: strings.hourLabel,
      value: switch (selectedStart) {
        _ when isFull => strings.fullDay,
        null => strings.chooseHour,
        final start => formatOperatingTime(start),
      },
      valueColor: selectedStart == null || isFull ? AmansiColors.textMuted : AmansiColors.textPrimary,
      trailing: isFull ? null : const AmansiIcon(AmansiIcons.chevronDown, size: 20, color: AmansiColors.textMuted),
      onTap: isFull ? null : () => _choose(context, free),
    );
  }
}
