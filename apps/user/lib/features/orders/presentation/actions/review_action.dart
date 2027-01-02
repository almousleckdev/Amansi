import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import '../../data/order_review_repository.dart';
import '../../data/order_review_submission.dart';
import '../../data/visit_to_review.dart';
import '../providers/order_review_provider.dart';
import '../providers/review_photo_picker_provider.dart';
import '../providers/to_review_provider.dart';
import '../widgets/review_sheet.dart';

Future<void> reviewOrder(BuildContext context, WidgetRef ref, OrderDto order, {required bool hasRider}) => _review(
  context,
  ref,
  kind: ReviewKind.delivery,
  restaurantName: order.business.displayName,
  hasRider: hasRider,
  send: (reviews, submission) => reviews.write(order.id, submission),
  refresh: () => ref.invalidate(orderReviewProvider(order.id)),
);

Future<void> reviewVisit(BuildContext context, WidgetRef ref, VisitToReview visit) => _review(
  context,
  ref,
  kind: ReviewKind.onSite,
  restaurantName: visit.restaurantName,
  send: (reviews, submission) => reviews.writeForVisit(visit.id, submission),
  refresh: () => ref.invalidate(toReviewProvider),
);

Future<void> _review(
  BuildContext context,
  WidgetRef ref, {
  required ReviewKind kind,
  required String restaurantName,
  bool hasRider = false,
  required Future<void> Function(OrderReviewRepository reviews, OrderReviewSubmission submission) send,
  required VoidCallback refresh,
}) async {
  final submission = await showAmansiModalSheet<OrderReviewSubmission>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (_) => ReviewSheet(
      kind: kind,
      restaurantName: restaurantName,
      hasRider: hasRider,
      pickPhoto: ref.read(reviewPhotoPickerProvider),
    ),
  );
  if (submission == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  try {
    await send(ref.read(orderReviewRepositoryProvider), submission);
    if (context.mounted) showAmansiMessage(context, l10n.reviewThanks, tone: AmansiMessageTone.success);
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  } finally {
    if (context.mounted) refresh();
  }
}
