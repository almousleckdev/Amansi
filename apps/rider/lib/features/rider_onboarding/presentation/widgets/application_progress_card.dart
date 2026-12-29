import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'application_progress_row.dart';

class ApplicationProgressCard extends StatelessWidget {
  const ApplicationProgressCard({super.key, required this.approved});

  final bool approved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reviewed = approved ? AmansiProgressStepState.done : AmansiProgressStepState.current;
    final decided = approved ? AmansiProgressStepState.done : AmansiProgressStepState.pending;
    return AmansiSectionCard(
      child: Column(
        children: [
          ApplicationProgressRow(number: 1, label: l10n.onbStepSubmitted, state: AmansiProgressStepState.done),
          ApplicationProgressRow(number: 2, label: l10n.onbStepReview, state: reviewed),
          ApplicationProgressRow(number: 3, label: l10n.onbStepDecision, state: decided, last: true),
        ],
      ),
    );
  }
}
