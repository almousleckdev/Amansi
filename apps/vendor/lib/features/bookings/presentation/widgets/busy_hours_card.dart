import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/hour_load.dart';

class BusyHoursCard extends StatefulWidget {
  const BusyHoursCard({super.key, required this.hours, required this.seats});

  final List<HourLoad> hours;
  final int seats;

  @override
  State<BusyHoursCard> createState() => _BusyHoursCardState();
}

class _BusyHoursCardState extends State<BusyHoursCard> {
  DateTime? _chosen;

  int get _selected {
    final chosen = widget.hours.indexWhere((hour) => hour.startsAt == _chosen);
    if (chosen >= 0) return chosen;
    var busiest = 0;
    for (final (index, hour) in widget.hours.indexed) {
      if (hour.guests > widget.hours[busiest].guests) busiest = index;
    }
    return busiest;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hours = widget.hours;
    final selected = hours[_selected];
    final time = formatOperatingTime(selected.startsAt);
    final guests = BookingStrings.of(context).guests(selected.guests);
    return AmansiSectionCard(
      title: l10n.busyHoursTitle,
      subtitle: widget.seats == 0 ? l10n.hourGuests(time, guests) : l10n.hourGuestsOfSeats(time, guests, widget.seats),
      child: Column(
        children: [
          AmansiBarChart(
            values: [for (final hour in hours) hour.guests],
            selectedIndex: _selected,
            semanticLabel: l10n.busyHoursTitle,
            onSelected: (index) => setState(() => _chosen = hours[index].startsAt),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Row(
            children: [
              for (final hour in hours)
                Expanded(
                  child: Text(
                    '${operatingTime(hour.startsAt).hour}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
