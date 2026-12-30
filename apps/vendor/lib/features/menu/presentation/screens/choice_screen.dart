import 'dart:math';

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
import '../../data/dish_choice.dart';
import '../choice_draft.dart';
import '../providers/menu_provider.dart';
import '../widgets/choice_options_section.dart';
import '../widgets/choice_rule_section.dart';

class ChoiceScreen extends ConsumerStatefulWidget {
  const ChoiceScreen({super.key, required this.dish, required this.choice});

  final Dish dish;
  final DishChoice? choice;

  @override
  ConsumerState<ChoiceScreen> createState() => _ChoiceScreenState();
}

class _ChoiceScreenState extends ConsumerState<ChoiceScreen> with ApiActionRunner {
  late final _draft = ChoiceDraft(
    choice: widget.choice,
    currency: widget.dish.price.currency,
    nextDisplayOrder: widget.dish.choices.fold(0, (next, choice) => max(next, choice.displayOrder + 1)),
  );

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _finish(Future<void> Function() send, String message) async {
    final done = await run(() => ref.read(menuProvider.notifier).changeAndReload(send));
    if (!done || !mounted) return;
    showAmansiMessage(context, message, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  Future<void> _save() => _finish(
    () => ref.read(menuRepositoryProvider).saveChoice(widget.dish.id, _draft.toChoice()),
    AppLocalizations.of(context).choiceSavedMessage,
  );

  Future<void> _remove(DishChoice choice, String choiceId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.removeChoiceTitle(choice.name),
      content: l10n.removeChoiceMessage,
      confirmText: l10n.removeChoiceAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await _finish(
      () => ref.read(menuRepositoryProvider).removeChoice(widget.dish.id, choiceId),
      l10n.choiceRemovedMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final choice = widget.choice;
    final choiceId = choice?.id;
    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) => UnsavedChangesGuard(
        hasChanges: _draft.hasChanges,
        saving: busy,
        child: Scaffold(
          backgroundColor: AmansiColors.surfaceMuted,
          appBar: AmansiAppBar(
            title: choice?.name ?? l10n.newChoiceTitle,
            actions: [
              if (choice != null && choiceId != null)
                AmansiIconButton(
                  icon: AmansiIcons.delete,
                  tooltip: l10n.removeChoiceAction,
                  onPressed: busy ? null : () => _remove(choice, choiceId),
                ),
            ],
          ),
          body: AbsorbPointer(
            absorbing: busy,
            child: ListView(
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                ChoiceRuleSection(draft: _draft),
                ChoiceOptionsSection(draft: _draft),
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
      ),
    );
  }
}
