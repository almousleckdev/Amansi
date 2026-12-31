import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_settings.dart';

class BookingRulesCard extends StatelessWidget {
  const BookingRulesCard({super.key, required this.settings, required this.onChanged});

  final BookingSettings settings;
  final ValueChanged<BookingSettings> onChanged;

  Future<void> _choose(
    BuildContext context,
    String title,
    List<int> choices,
    String Function(int choice) describe,
    BookingSettings Function(int choice) changed,
  ) async {
    final chosen = await showAmansiChoiceSheet<int>(
      context: context,
      title: title,
      cancelLabel: AppLocalizations.of(context).cancelAction,
      choices: [for (final choice in choices) AmansiChoice(value: choice, label: describe(choice))],
    );
    if (chosen != null) onChanged(changed(chosen));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String visit(int minutes) =>
        minutes % 60 == 0 ? l10n.hoursLong(minutes ~/ 60) : l10n.hoursAndHalfLong(minutes ~/ 60);
    Widget rule(
      AmansiIconData icon,
      String label,
      int value,
      List<int> choices,
      String Function(int choice) describe,
      BookingSettings Function(int choice) changed,
    ) => AmansiDetailRow(
      icon: icon,
      label: label,
      value: describe(value),
      trailing: const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
      onTap: () => _choose(context, label, choices, describe, changed),
    );
    return AmansiSectionCard(
      title: l10n.bookingRulesTitle,
      child: Column(
        children: [
          rule(
            AmansiIcons.waiting,
            l10n.visitLengthLabel,
            settings.visitMinutes,
            BookingSettings.visitChoices,
            visit,
            (minutes) => settings.copyWith(visitMinutes: minutes),
          ),
          rule(
            AmansiIcons.time,
            l10n.minNoticeLabel,
            settings.minNoticeHours,
            BookingSettings.noticeChoices,
            l10n.hoursBefore,
            (hours) => settings.copyWith(minNoticeHours: hours),
          ),
          rule(
            AmansiIcons.guests,
            l10n.largestPartyLabel,
            settings.largestParty,
            BookingSettings.largestPartyChoices,
            l10n.guestsAtMost,
            (guests) => settings.copyWith(largestParty: guests),
          ),
        ],
      ),
    );
  }
}
