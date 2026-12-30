import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'application_progress_row.dart';
import 'strings/application_form_strings.dart';

class ApplicationProgressCard extends StatelessWidget {
  const ApplicationProgressCard({super.key, required this.approved});

  final bool approved;

  @override
  Widget build(BuildContext context) {
    final strings = ApplicationFormStrings.of(context);
    final reviewed = approved ? AmansiProgressStepState.done : AmansiProgressStepState.current;
    final decided = approved ? AmansiProgressStepState.done : AmansiProgressStepState.pending;
    return AmansiSectionCard(
      child: Column(
        children: [
          ApplicationProgressRow(number: 1, label: strings.stepSubmitted, state: AmansiProgressStepState.done),
          ApplicationProgressRow(number: 2, label: strings.stepReview, state: reviewed),
          ApplicationProgressRow(number: 3, label: strings.stepDecision, state: decided, last: true),
        ],
      ),
    );
  }
}
