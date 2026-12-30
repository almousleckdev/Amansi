import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/dish.dart';
import '../providers/menu_provider.dart';

class DishAvailabilitySwitch extends ConsumerStatefulWidget {
  const DishAvailabilitySwitch({super.key, required this.dish});

  final Dish dish;

  @override
  ConsumerState<DishAvailabilitySwitch> createState() => _DishAvailabilitySwitchState();
}

class _DishAvailabilitySwitchState extends ConsumerState<DishAvailabilitySwitch> with ApiActionRunner {
  void _change(bool available) =>
      run(() => ref.read(menuProvider.notifier).setAvailable(widget.dish, available: available));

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
