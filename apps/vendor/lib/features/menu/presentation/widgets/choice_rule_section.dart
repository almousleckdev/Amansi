import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../choice_draft.dart';
import 'choice_limit_row.dart';

class ChoiceRuleSection extends StatelessWidget {
  const ChoiceRuleSection({super.key, required this.draft});

  final ChoiceDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.m,
      children: [
        ApplicationLabel(
          label: l10n.choiceNameLabel,
          child: ApplicationTextField(
            controller: draft.name,
            hint: l10n.choiceNameHint,
            inputFormatters: [LengthLimitingTextInputFormatter(ChoiceDraft.longestName)],
          ),
        ),
        ApplicationLabel(
          label: l10n.choiceCountLabel,
          child: Wrap(
            spacing: AmansiSpacing.s,
            children: [
              for (final several in const [false, true])
                AmansiFilterChip(
                  label: several ? l10n.choiceSeveralAction : l10n.choiceOneAction,
                  selected: draft.several == several,
                  onTap: () => draft.chooseSeveral(several: several),
                ),
            ],
          ),
        ),
        AmansiSectionCard(
          title: l10n.choiceRequiredTitle,
          subtitle: l10n.choiceRequiredMessage,
          trailing: Semantics(
            label: l10n.choiceRequiredTitle,
            child: AmansiSwitch(
              value: draft.required,
              onChanged: (required) => draft.chooseRequired(required: required),
            ),
          ),
          child: Column(
            children: [
              if (draft.several && draft.required)
                ChoiceLimitRow(
                  label: l10n.choiceMinimumLabel,
                  value: draft.minimum,
                  onChanged: draft.changeMinimum,
                  canLower: draft.canLowerMinimum,
                  canRaise: draft.canRaiseMinimum,
                ),
              if (draft.several)
                ChoiceLimitRow(
                  label: l10n.choiceMaximumLabel,
                  value: draft.maximum,
                  onChanged: draft.changeMaximum,
                  canLower: draft.canLowerMaximum,
                  canRaise: draft.canRaiseMaximum,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
