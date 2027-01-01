import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/widgets/highlighted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/promotion_preview_provider.dart';
import '../words/offer_amount.dart';

class PromotionPreviewCard extends ConsumerWidget {
  const PromotionPreviewCard({super.key, required this.kind});

  final DiscountKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final answer = ref.watch(promotionPreviewProvider);
    final example = answer.valueOrNull?.example;
    final raised = answer.valueOrNull?.recentlyRaisedDishes ?? const <String>[];
    String amount(int value) => offerAmount(value, l10n.localeName);
    return Column(
      spacing: AmansiSpacing.s,
      children: [
        if (answer.isLoading) const Center(child: ShimmerCircle(diameter: 18)),
        if (answer.error case final ApiException failure) HighlightedNote(note: localizeApiError(context, failure)),
        if (example != null)
          AmansiSectionCard(
            title: l10n.discountExampleTitle(
              kind == DiscountKind.oneFree ? l10n.twoOfDish(example.dishName) : example.dishName,
              amount(example.price),
            ),
            child: Column(
              children: [
                AmansiFactRow(label: l10n.customerPaysFact, value: amount(example.customerPays)),
                AmansiFactRow(label: l10n.discountPaidByYouFact, value: '-${amount(example.discount)}'),
                AmansiFactRow(label: l10n.youReceiveFact, value: amount(example.restaurantReceives)),
              ],
            ),
          ),
        if (raised.isNotEmpty) HighlightedNote(note: l10n.recentlyRaisedNote(raised.join(', '))),
      ],
    );
  }
}
