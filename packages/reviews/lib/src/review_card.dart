import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'review_dto.dart';
import 'review_photo_strip.dart';
import 'review_reply_box.dart';
import 'reviewer_avatar.dart';
import 'strings/review_strings.dart';
import 'visit_marks_list.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.review,
    required this.now,
    this.place,
    this.notice,
    this.replyTitle,
    this.actions = const [],
  });

  final ReviewDto review;
  final DateTime now;
  final String? place;
  final Widget? notice;
  final String? replyTitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final strings = ReviewStrings.of(context);
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.surfaceMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReviewerAvatar(name: review.reviewerName, imageUrl: review.reviewerAvatarUrl),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      [strings.kind(review.kind), ?place].join(', '),
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    AmansiStarRating(value: review.rating, size: 14),
                  ],
                ),
              ),
              AmansiRowTrailing(
                child: Text(
                  strings.age(review.createdAt, now),
                  style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                ),
              ),
            ],
          ),
          if (notice case final notice?) ...[const SizedBox(height: AmansiSpacing.s), notice],
          if (review.marks case final marks?) ...[
            const SizedBox(height: AmansiSpacing.s),
            VisitMarksList(marks: marks),
          ],
          if (review.comment case final comment?) ...[const SizedBox(height: AmansiSpacing.s), Text(comment)],
          if (review.imageUrls.isNotEmpty) ...[
            const SizedBox(height: AmansiSpacing.s),
            ReviewPhotoStrip(urls: review.imageUrls),
          ],
          if (review.reply case final reply?) ...[
            const SizedBox(height: AmansiSpacing.s),
            ReviewReplyBox(title: replyTitle ?? strings.restaurantReply, body: reply.body),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AmansiSpacing.xs),
            SizedBox(
              width: double.infinity,
              child: Wrap(alignment: WrapAlignment.end, spacing: AmansiSpacing.m, children: actions),
            ),
          ],
        ],
      ),
    );
  }
}
