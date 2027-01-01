import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  FeedbackKind _kind = FeedbackKind.issue;

  Future<void> _send(int? rating, String? message) async {
    try {
      await ref.read(feedbackRepositoryProvider).send(kind: _kind, rating: rating, message: message);
      if (!mounted) return;
      showAmansiMessage(context, AppLocalizations.of(context).feedbackSentMessage, tone: AmansiMessageTone.success);
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  String _label(AppLocalizations l10n, FeedbackKind kind) => switch (kind) {
    FeedbackKind.issue => l10n.feedbackIssueTitle,
    FeedbackKind.improvement => l10n.feedbackImprovementTitle,
    FeedbackKind.review => l10n.feedbackReviewTitle,
  };

  String _hint(AppLocalizations l10n) => switch (_kind) {
    FeedbackKind.issue => l10n.feedbackIssueHint,
    FeedbackKind.improvement => l10n.feedbackImprovementHint,
    FeedbackKind.review => l10n.feedbackReviewHint,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.helpFeedbackTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          AmansiTabBar(
            labels: [for (final kind in FeedbackKind.values) _label(l10n, kind)],
            selectedIndex: FeedbackKind.values.indexOf(_kind),
            onChanged: (index) => setState(() => _kind = FeedbackKind.values[index]),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiFeedbackForm(
            withRating: _kind == FeedbackKind.review,
            hintText: _hint(l10n),
            sendLabel: l10n.feedbackSendAction,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}
