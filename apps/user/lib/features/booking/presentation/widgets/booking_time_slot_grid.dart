import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import '../../data/slot_dto.dart';
import 'booking_time_slot_chip.dart';

class BookingTimeSlotGrid extends StatelessWidget {
  const BookingTimeSlotGrid({super.key, required this.slots, required this.selectedStart, required this.onChoose});

  static const _gap = AmansiSpacing.s;
  static const _minChipWidth = 72.0;

  final List<SlotDto> slots;
  final DateTime? selectedStart;
  final ValueChanged<SlotDto> onChoose;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + _gap) / (_minChipWidth + _gap)).floor().clamp(2, 5);
        final chipWidth = (constraints.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final slot in slots)
              SizedBox(
                width: chipWidth,
                child: BookingTimeSlotChip(
                  label: formatOperatingTime(slot.startsAt),
                  selected: selectedStart == slot.startsAt,
                  onTap: slot.available ? () => onChoose(slot) : null,
                ),
              ),
          ],
        );
      },
    );
  }
}
