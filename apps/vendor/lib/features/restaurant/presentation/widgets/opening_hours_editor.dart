import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../opening_week_draft.dart';
import 'opening_day_row.dart';

class OpeningHoursEditor extends StatelessWidget {
  const OpeningHoursEditor({super.key, required this.week});

  final OpeningWeekDraft week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationProblemSpot(
      present: !week.isComplete,
      child: ApplicationFieldBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AmansiSpacing.s),
            Text(l10n.openingHoursTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            for (final day in week.days) OpeningDayRow(day: day, onChanged: week.changeDay),
            if (!week.isOpenSomeDay)
              Text(l10n.noOpenDayMessage, style: const TextStyle(color: AmansiColors.danger, fontSize: 12)),
            AmansiTextButton(fontSize: 14, label: l10n.sameHoursAction, onPressed: week.copyFirstOpenDayToAll),
          ],
        ),
      ),
    );
  }
}
