import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/taken_hours.dart';

class WatchTableSheet extends StatefulWidget {
  const WatchTableSheet({
    super.key,
    required this.day,
    required this.partySize,
    required this.hours,
    required this.onWatch,
  });

  final DateTime day;
  final int partySize;
  final TakenHours hours;
  final Future<String?> Function(String from, String until) onWatch;

  @override
  State<WatchTableSheet> createState() => _WatchTableSheetState();
}

class _WatchTableSheetState extends State<WatchTableSheet> {
  late String _from = widget.hours.from;
  late String _until = widget.hours.until;
  bool _sending = false;
  String? _error;

  Future<void> _choose(String title, String selected, List<String> hours, void Function(String) keep) async {
    final hour = await showAmansiListPicker(
      context: context,
      title: title,
      choices: [for (final hour in hours) AmansiChoice(value: hour, label: hour)],
      selected: selected,
      doneLabel: BookingStrings.of(context).doneLabel,
    );
    if (hour == null || !mounted) return;
    setState(() {
      keep(hour);
      _error = null;
    });
  }

  void _startAt(String hour) {
    _from = hour;
    if (_until.compareTo(hour) < 0) _until = hour;
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final error = await widget.onWatch(_from, _until);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _sending = false;
      _error = error;
    });
  }

  Widget _hour(String label, String hour, VoidCallback onTap) => AmansiDetailRow(
    icon: AmansiIcons.time,
    label: label,
    value: hour,
    trailing: const AmansiIcon(AmansiIcons.chevronDown, size: 20, color: AmansiColors.textMuted),
    onTap: onTap,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final hours = widget.hours.hours;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.watchTableTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(
              '${strings.wholeDay(widget.day)}, ${strings.guests(widget.partySize)}',
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.s),
            _hour(l10n.watchTableFrom, _from, () => _choose(l10n.watchTableFrom, _from, hours, _startAt)),
            const AmansiDivider(),
            _hour(
              l10n.watchTableUntil,
              _until,
              () => _choose(l10n.watchTableUntil, _until, [
                for (final hour in hours)
                  if (hour.compareTo(_from) >= 0) hour,
              ], (hour) => _until = hour),
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiNote(icon: AmansiIcons.info, message: l10n.watchTableNotice),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: AmansiSpacing.s),
                child: Text(error, style: const TextStyle(color: AmansiColors.danger)),
              ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(
              label: l10n.watchTableConfirm,
              pill: true,
              loading: _sending,
              onPressed: _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
