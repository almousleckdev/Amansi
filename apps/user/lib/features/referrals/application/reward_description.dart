import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../l10n/generated/app_localizations.dart';

class RewardDescription {
  const RewardDescription._();

  static String of(
    AppLocalizations l10n,
    String localeName, {
    required bool percentage,
    required int value,
    int? maxDiscount,
    int? minimumOrder,
    int? validDays,
  }) {
    final parts = <String>[
      percentage
          ? l10n.rewardPercentOff(percentLabel(value, localeName))
          : l10n.rewardFixedOff(_money(value, localeName)),
      if (percentage && maxDiscount != null) l10n.rewardUpTo(_money(maxDiscount, localeName)),
      if (minimumOrder != null) l10n.rewardMinimumOrder(_money(minimumOrder, localeName)),
      if (validDays != null) l10n.rewardValidDays(validDays),
    ];
    return parts.join(', ');
  }

  static String _money(int amount, String localeName) =>
      MoneyDto(amountMinorUnits: amount, currency: 'XOF').format(localeName);
}
