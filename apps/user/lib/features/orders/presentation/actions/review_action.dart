import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import '../../data/order_review_submission.dart';
import '../providers/order_review_provider.dart';
import '../providers/review_photo_picker_provider.dart';
import '../widgets/review_sheet.dart';

Future<void> reviewOrder(BuildContext context, WidgetRef ref, OrderDto order, {required bool hasRider}) async {
  final submission = await showAmansiModalSheet<OrderReviewSubmission>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (_) => ReviewSheet(
      restaurantName: order.business.displayName,
      hasRider: hasRider,
      pickPhoto: ref.read(reviewPhotoPickerProvider),
    ),
  );
  if (submission == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  try {
    await ref.read(orderReviewRepositoryProvider).write(order.id, submission);
    ref.invalidate(orderReviewProvider(order.id));
    if (context.mounted) showAmansiMessage(context, l10n.reviewThanks, tone: AmansiMessageTone.success);
  } on ApiException catch (error) {
    ref.invalidate(orderReviewProvider(order.id));
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
