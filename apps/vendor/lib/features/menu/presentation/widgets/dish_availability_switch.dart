import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../loyalty/presentation/ask_gift_replacement.dart';
import '../../../loyalty/presentation/providers/loyalty_provider.dart';
import '../../data/dish.dart';
import '../providers/menu_provider.dart';

class DishAvailabilitySwitch extends ConsumerStatefulWidget {
  const DishAvailabilitySwitch({super.key, required this.dish});

  final Dish dish;

  @override
  ConsumerState<DishAvailabilitySwitch> createState() => _DishAvailabilitySwitchState();
}

class _DishAvailabilitySwitchState extends ConsumerState<DishAvailabilitySwitch> with ApiActionRunner {
  Future<void> _set({required bool available}) =>
      ref.read(menuProvider.notifier).setAvailable(widget.dish, available: available);

  bool get _mayChooseTheGift =>
      ref.read(vendorAccountProvider).valueOrNull?.can(VendorPermission.promotionManage) ?? false;

  Future<void> _change(bool available) async {
    var isTheGift = false;
    await run(() async {
      try {
        await _set(available: available);
      } on ApiException catch (failure) {
        isTheGift = failure.code == 'DISH_IS_A_GIFT' && _mayChooseTheGift;
        if (!isTheGift) rethrow;
      }
    });
    if (isTheGift && mounted) await _replaceTheGift();
  }

  Future<void> _replaceTheGift() async {
    final dishes = ref.read(menuProvider).valueOrNull?.dishes ?? const <Dish>[];
    final replacement = await askGiftReplacement(context, widget.dish, dishes);
    if (replacement == null || !mounted) return;
    await run(() async {
      await ref.read(loyaltyRepositoryProvider).replaceDish(widget.dish.id, replacement.id);
      await _set(available: false);
    });
    ref.invalidate(loyaltyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.dish.available;
    final allowed = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.menuAvailability) ?? false),
    );
    return Semantics(
      label: AppLocalizations.of(context).dishAvailableLabel(widget.dish.name),
      child: AmansiSwitch(value: busy ? !available : available, onChanged: allowed && !busy ? _change : null),
    );
  }
}
