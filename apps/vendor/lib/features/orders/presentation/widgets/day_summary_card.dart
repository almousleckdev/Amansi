import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../restaurant/presentation/providers/day_figures_provider.dart';
import '../../../restaurant/presentation/widgets/figure_value.dart';
import '../formatting/average_preparation.dart';
import '../providers/delivered_today_provider.dart';

class DaySummaryCard extends ConsumerWidget {
  const DaySummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seesMoney = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.financeRead) ?? false),
    );
    final delivered = ref.watch(deliveredTodayProvider).valueOrNull;
    if (seesMoney) {
      ref.listen(deliveredTodayProvider, (before, after) {
        if (before?.valueOrNull != null && after.hasValue) ref.read(dayFiguresProvider.notifier).refreshQuietly();
      });
    }
    final minutes = delivered == null ? null : averagePreparationMinutes(delivered);
    final figures = [
      (delivered == null ? null : deliveredTodayCount(delivered), l10n.deliveredCaption),
      if (seesMoney)
        (ref.watch(dayFiguresProvider).valueOrNull?.sales.formatAmount(l10n.localeName), l10n.salesCaption),
      (minutes == null ? null : l10n.minutesOption(minutes), l10n.averagePreparationCaption),
    ];
    return AmansiSectionCard(
      title: l10n.todayTitle,
      child: Row(
        spacing: AmansiSpacing.s,
        children: [
          for (final (value, caption) in figures)
            Expanded(
              child: FigureValue(
                value: value,
                caption: caption,
                valueColor: AmansiColors.textPrimary,
                captionColor: AmansiColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
