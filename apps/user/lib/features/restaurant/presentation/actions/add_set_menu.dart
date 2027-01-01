import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/set_menu.dart';
import '../../data/menu_product_dto.dart';
import '../widgets/choose_options_dialog.dart';
import '../widgets/item_submission.dart';
import 'add_to_cart.dart';
import 'submit_to_cart.dart';

Future<void> addSetMenu(
  BuildContext context,
  WidgetRef ref, {
  required String locationId,
  required SetMenu menu,
}) async {
  for (final dish in menu.dishes) {
    final outcome = dish.optionGroups.isEmpty
        ? await addToCart(context, ref, locationId: locationId, productId: dish.id)
        : await _addWithOptions(context, ref, locationId, dish);
    if (!context.mounted) return;
    if (outcome.message case final problem?) showAmansiMessage(context, problem, tone: AmansiMessageTone.error);
    if (!outcome.closes) return;
  }
  showAmansiMessage(context, AppLocalizations.of(context).setMenuAddedMessage, tone: AmansiMessageTone.success);
}

Future<ItemSubmission> _addWithOptions(
  BuildContext context,
  WidgetRef ref,
  String locationId,
  MenuProductDto dish,
) async {
  var outcome = const ItemSubmission.cancelled();
  final submit = submitToCart(ref, locationId: locationId, productId: dish.id);
  await ChooseOptionsDialog.show(
    context,
    product: dish,
    onSubmit: (context, selection) async {
      final answer = await submit(context, selection);
      if (answer.closes) outcome = answer;
      return answer;
    },
  );
  return outcome;
}
