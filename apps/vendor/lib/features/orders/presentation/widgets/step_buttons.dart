import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class StepButtons extends StatelessWidget {
  const StepButtons({super.key, required this.label, required this.busy, required this.onPressed, this.onCancel});

  final String label;
  final bool busy;
  final VoidCallback onPressed;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ActionButton(label: label, loading: busy, onPressed: onPressed),
      if (onCancel != null) ...[
        const SizedBox(height: AmansiSpacing.s),
        ActionButton.secondary(
          label: AppLocalizations.of(context).cancelOrderAction,
          onPressed: busy ? null : onCancel,
        ),
      ],
    ],
  );
}
