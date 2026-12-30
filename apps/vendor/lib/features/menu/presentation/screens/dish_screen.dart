import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import '../../data/menu_section.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final menu = ref.watch(menuProvider).valueOrNull;
    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) {
        final saved = _draft.saved;
        final dish = saved == null ? null : menu?.dish(saved.id) ?? saved;
        return UnsavedChangesGuard(
          hasChanges: _draft.hasChanges,
          saving: busy,
          child: Scaffold(
            backgroundColor: AmansiColors.surfaceMuted,
            appBar: AmansiAppBar(title: dish?.name ?? l10n.newDishTitle),
            body: AbsorbPointer(
              absorbing: busy,
              child: ListView(
                padding: const EdgeInsets.all(AmansiSpacing.m),
                children: [
                  if (dish != null) DishAvailabilitySection(dish: dish),
                  DishPhotosSection(draft: _draft),
                  DishDetailsSection(draft: _draft, sections: menu?.sections ?? const <MenuSection>[]),
                  DishChoicesSection(dish: dish),
                ],
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              child: ActionButton(
                label: l10n.saveAction,
                loading: busy,
                onPressed: _draft.isComplete && _draft.hasChanges ? _save : null,
              ),
            ),
          ),
        );
      },
    );
  }
}
