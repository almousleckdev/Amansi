import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import 'strings/feedback_strings.dart';

class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({super.key, required this.kind, required this.send, required this.describeError});

  final FeedbackKind kind;
  final Future<void> Function({required FeedbackKind kind, int? rating, String? message}) send;
  final String Function(BuildContext context, ApiException failure) describeError;

  Future<void> _send(BuildContext context, int? rating, String? message) async {
    try {
      await send(kind: kind, rating: rating, message: message);
      if (!context.mounted) return;
      showAmansiMessage(context, FeedbackStrings.of(context).sent, tone: AmansiMessageTone.success);
      Navigator.of(context).pop();
    } on ApiException catch (failure) {
      if (!context.mounted) return;
      showAmansiMessage(context, describeError(context, failure), tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = FeedbackStrings.of(context);
    return AmansiFeedbackForm(
      withRating: kind == FeedbackKind.review,
      hintText: strings.hint(kind),
      sendLabel: strings.send,
      onSend: (rating, message) => _send(context, rating, message),
    );
  }
}
