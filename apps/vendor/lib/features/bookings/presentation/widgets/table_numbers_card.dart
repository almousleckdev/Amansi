import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/two_columns.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../table_range_draft.dart';

class TableNumbersCard extends StatelessWidget {
  const TableNumbersCard({super.key, required this.draft, required this.most, required this.highest});

  final TableRangeDraft draft;
  final int most;
  final int highest;

  Widget _number(String label, TextEditingController controller) => ApplicationLabel(
    label: label,
    child: ApplicationTextField(
      controller: controller,
      hint: '',
      color: AmansiColors.surfaceMuted,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter('$highest'.length)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.whichNumbersTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AmansiSpacing.s,
        children: [
          TwoColumns(children: [_number(l10n.fromTableLabel, draft.first), _number(l10n.toTableLabel, draft.last)]),
          if (draft.last.text.isEmpty || draft.isOutsideLimits)
            MutedNote(l10n.tableRangeLimits(highest, most))
          else
            MutedNote(
              [
                l10n.newTablesCount(draft.newNumbers.length),
                if (draft.skipsNumbers) l10n.existingTablesKeepCode,
              ].join(' '),
            ),
        ],
      ),
    );
  }
}
