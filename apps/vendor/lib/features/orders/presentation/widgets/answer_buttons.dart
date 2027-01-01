import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class AnswerButtons extends StatelessWidget {
  const AnswerButtons({super.key, required this.onRefuse, required this.onAccept, this.accepting = false});

  final VoidCallback onRefuse;
  final VoidCallback onAccept;
  final bool accepting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: ActionButton.secondary(label: l10n.refuseAction, onPressed: accepting ? null : onRefuse),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          flex: 2,
          child: ActionButton(label: l10n.acceptAction, loading: accepting, onPressed: onAccept),
        ),
      ],
    );
  }
}
