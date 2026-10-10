import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../actions/tip_rider_action.dart';
import '../providers/order_tip_status_provider.dart';

class TipActionTile extends ConsumerWidget {
  const TipActionTile({super.key, required this.orderId});

  static const buttonKey = Key('tip_action_button');

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final status = ref.watch(orderTipStatusProvider(orderId)).valueOrNull;
    if (status == null) return const SizedBox.shrink();
    final tip = status.tip;
    if (status.alreadyTipped && tip != null) {
      return Center(
        child: Text(
          l10n.tipGivenLabel(tip.amount.format(localeName)),
          style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
        ),
      );
    }
    if (!status.canTip) return const SizedBox.shrink();
    return AmansiButton(
      key: buttonKey,
      label: l10n.tipRiderAction,
      secondary: true,
      onPressed: () => tipRider(context, ref, orderId, status),
    );
  }
}
