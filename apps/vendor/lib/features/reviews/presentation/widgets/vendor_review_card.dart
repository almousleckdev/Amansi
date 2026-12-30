import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/ask_in_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_review.dart';
import '../providers/review_list_controller.dart';

class VendorReviewCard extends ConsumerStatefulWidget {
  const VendorReviewCard({super.key, required this.entry, required this.list, required this.canRespond, this.place});

  final VendorReview entry;
  final ReviewListController list;
  final bool canRespond;
  final String? place;

  @override
  ConsumerState<VendorReviewCard> createState() => _VendorReviewCardState();
}

class _VendorReviewCardState extends ConsumerState<VendorReviewCard> with ApiActionRunner {
  static const _maxReplyLength = 1000;

  VendorReview get _entry => widget.entry;

  Future<void> _reply() {
    final l10n = AppLocalizations.of(context);
    final reviews = ref.read(reviewRepositoryProvider);
    return askInSheet(
      context,
      title: l10n.replyTitle(_entry.review.reviewerName),
      message: l10n.replyIsPublic,
      hintText: l10n.yourReplyTitle,
      maxLength: _maxReplyLength,
      initialText: _entry.review.reply?.body ?? '',
      submitLabel: l10n.publishReplyAction,
      submitColor: AmansiColors.primary,
      doneMessage: l10n.replyPublishedMessage,
      send: (body) =>
          widget.list.answer(_entry, () async => _entry.withReply(await reviews.reply(_entry.review.id, body))),
    );
  }

  Future<void> _report() async {
    final reason = await chooseReviewReportReason(context);
    if (reason == null || !mounted) return;
    final reviews = ref.read(reviewRepositoryProvider);
    final sent = await run(
      () => widget.list.answer(_entry, () async {
        await reviews.report(_entry.review.id, reason);
        return _entry.markedReported();
      }),
    );
    if (!sent || !mounted) return;
    showAmansiMessage(context, ReviewStrings.of(context).reportSent, tone: AmansiMessageTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = ReviewStrings.of(context);
    return ReviewCard(
      review: _entry.review,
      now: ref.watch(clockProvider)(),
      place: widget.place,
      replyTitle: l10n.yourReplyTitle,
      notice: _entry.hidden ? AmansiStatusPill(label: l10n.reviewRemovedLabel, tone: AmansiStatusTone.negative) : null,
      actions: [
        if (widget.canRespond && !_entry.hidden) ...[
          AmansiTextButton(
            label: _entry.reported ? l10n.reviewReportedLabel : strings.reportAction,
            color: AmansiColors.textMuted,
            onPressed: _entry.reported || busy ? null : () => unawaited(_report()),
          ),
          AmansiTextButton(
            label: _entry.review.reply == null ? l10n.replyAction : l10n.editReplyAction,
            onPressed: () => unawaited(_reply()),
          ),
        ],
      ],
    );
  }
}
