import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../reviews/presentation/providers/rating_summary_provider.dart';
import '../providers/day_figures_provider.dart';
import 'figure_value.dart';

class TodayFigures extends ConsumerWidget {
  const TodayFigures({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final answer = ref.watch(dayFiguresProvider);
    if (answer.hasError && !answer.hasValue) {
      return AmansiTextButton(
        label: l10n.figuresUnavailable,
        color: AmansiColors.surface,
        fontSize: 14,
        onPressed: () => ref.invalidate(dayFiguresProvider),
      );
    }
    final figures = answer.valueOrNull;
    final rating = ref.watch(ratingSummaryProvider).valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.todaySales, style: const TextStyle(fontSize: 14, color: AmansiColors.surface)),
        Text(
          figures?.sales.format(locale) ?? '–',
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: AmansiColors.surface),
        ),
        const SizedBox(height: AmansiSpacing.s),
        Row(
          spacing: AmansiSpacing.s,
          children: [
            Expanded(
              child: FigureValue(value: figures?.orders.toString(), caption: l10n.todayOrders),
            ),
            Expanded(
              child: FigureValue(
                value: figures == null || figures.orders == 0 ? null : figures.averageOrder.formatAmount(locale),
                caption: l10n.todayAverage,
              ),
            ),
            Expanded(
              child: FigureValue(
                value: rating == null || rating.count == 0 ? null : NumberFormat('0.0', locale).format(rating.average),
                caption: l10n.ratingCaption,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
