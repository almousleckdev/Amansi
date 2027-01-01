import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/chip_choice.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/weekday_name.dart';
import '../../data/promotion_hours.dart';
import '../drafts/promotion_draft.dart';
import '../words/promotion_words.dart';
import 'clock_field.dart';

class PromotionHoursSection extends StatelessWidget {
  const PromotionHoursSection({super.key, required this.draft});

  final PromotionDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hours = draft.hours;
    return ApplicationSection(
      title: l10n.promotionHoursSection,
      children: [
        ChipChoice(
          choices: PromotionHours.everyDay,
          describe: (day) => toBeginningOfSentenceCase(weekdayName(context, day)),
          isSelected: hours.weekdays.contains,
          onSelected: draft.toggleWeekday,
        ),
        ChipChoice(
          choices: const [false, true],
          describe: (limited) => limited ? l10n.chosenHoursChoice : l10n.wholeDayChoice,
          isSelected: (limited) => limited != hours.isWholeDay,
          onSelected: (limited) => draft.limitHours(limited: limited),
        ),
        if (hours.from case final from?)
          if (hours.until case final until?)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AmansiSpacing.s,
              children: [
                Expanded(
                  child: ClockField(
                    label: l10n.fromHourLabel,
                    minutes: from,
                    onChanged: (minutes) => draft.changeHours(from: minutes),
                  ),
                ),
                Expanded(
                  child: ClockField(
                    label: l10n.untilHourLabel,
                    minutes: until,
                    onChanged: (minutes) => draft.changeHours(until: minutes),
                    error: from == until ? l10n.sameHoursMessage : null,
                  ),
                ),
              ],
            ),
        MutedNote(hours.weekdays.isEmpty ? l10n.chooseADayMessage : hours.describe(context)),
      ],
    );
  }
}
