import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/feedback_kind.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _controller = TextEditingController();
  FeedbackKind _kind = FeedbackKind.issue;
  int? _rating;
  bool _sending = false;

  bool get _isReview => _kind == FeedbackKind.review;
  bool get _canSend => _isReview ? _rating != null : _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final text = _controller.text.trim();
    try {
      await ref
          .read(feedbackRepositoryProvider)
          .send(kind: _kind, rating: _isReview ? _rating : null, message: text.isEmpty ? null : text);
      if (!mounted) return;
      showAmansiMessage(context, AppLocalizations.of(context).feedbackSentMessage);
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _sending = false);
        showAmansiMessage(context, localizeApiError(context, error));
      }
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
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.helpFeedbackTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          Wrap(
            spacing: AmansiSpacing.s,
            runSpacing: AmansiSpacing.s,
            children: [
              for (final kind in FeedbackKind.values)
                AmansiChip(
                  label: _label(l10n, kind),
                  selected: kind == _kind,
                  onPressed: () => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: AmansiSpacing.m),
          if (_isReview) ...[
            AmansiRatingPicker(value: _rating, onChanged: (value) => setState(() => _rating = value)),
            const SizedBox(height: AmansiSpacing.m),
          ],
          AmansiInput(
            hintText: _hint(l10n),
            controller: _controller,
            style: AmansiInputStyle.plain,
            minLines: 5,
            maxLines: 8,
            maxLength: 1000,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(label: l10n.feedbackSendAction, loading: _sending, onPressed: _canSend ? _send : null),
        ],
      ),
    );
  }
}
