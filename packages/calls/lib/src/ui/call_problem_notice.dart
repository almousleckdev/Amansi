import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../models/call_problem.dart';
import '../strings/call_strings.dart';

Future<bool> showCallProblem(
  BuildContext context,
  CallProblem problem, {
  required Future<void> Function() openSettings,
}) async {
  final strings = CallStrings.of(context);
  if (problem != CallProblem.microphoneRefused) {
    showAmansiMessage(context, strings.problem(problem), tone: AmansiMessageTone.error);
    return false;
  }
  final confirmed = await showAmansiConfirmationDialog(
    context: context,
    title: strings.microphoneTitle,
    content: strings.microphoneMessage,
    confirmText: strings.openSettings,
    cancelText: strings.notNow,
  );
  if (confirmed) await openSettings();
  return confirmed;
}
