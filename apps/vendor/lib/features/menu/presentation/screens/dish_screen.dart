import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import '../../data/menu_section.dart';
import '../../data/restaurant_menu.dart';
import '../dish_draft.dart';
import '../dish_saver.dart';
import '../providers/menu_provider.dart';
import '../widgets/dish_availability_section.dart';
import '../widgets/dish_choices_section.dart';
import '../widgets/dish_details_section.dart';
import '../widgets/dish_photos_section.dart';

class DishScreen extends ConsumerStatefulWidget {
  const DishScreen({super.key, required this.dish});

  final Dish? dish;

  @override
  ConsumerState<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends ConsumerState<DishScreen> with ApiActionRunner {
  late final _draft = DishDraft(
    dish: widget.dish,
    sectionIds: switch (widget.dish) {
      null => const {},
      final dish => ref.read(menuProvider).valueOrNull?.sectionIdsOf(dish.id) ?? const {},
    },
  );

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final creating = _draft.saved == null;
    final saver = DishSaver(ref.read(menuRepositoryProvider));
    final saved = await run(() => ref.read(menuProvider.notifier).changeAndReload(() => saver.save(_draft)));
    if (!saved || !mounted) return;
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(
      context,
      creating ? l10n.dishAddedMessage : l10n.dishSavedMessage,
      tone: AmansiMessageTone.success,
    );
    if (!creating) Navigator.of(context).pop();
  }

  Dish? _latest(RestaurantMenu? menu) => switch (_draft.saved) {
    null => null,
    final saved => menu?.dish(saved.id) ?? saved,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final menu = ref.watch(menuProvider).valueOrNull;
    return SaveScaffold(
      title: _latest(menu)?.name ?? l10n.newDishTitle,
      draft: _draft,
      saving: busy,
      onSave: _save,
      builder: (_) {
        final dish = _latest(menu);
        return [
          if (dish != null) DishAvailabilitySection(dish: dish),
          DishPhotosSection(draft: _draft),
          DishDetailsSection(draft: _draft, sections: menu?.sections ?? const <MenuSection>[]),
          DishChoicesSection(dish: dish),
        ];
      },
    );
  }
}
