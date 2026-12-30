import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../forms/form_draft.dart';
import 'action_button.dart';
import 'bottom_action_bar.dart';
import 'unsaved_changes_guard.dart';

class SaveScaffold extends StatelessWidget {
  const SaveScaffold({
    super.key,
    required this.title,
    required this.draft,
    required this.saving,
    required this.onSave,
    required this.builder,
    this.actions = const [],
  });

  final String title;
  final FormDraft draft;
  final bool saving;
  final VoidCallback onSave;
  final List<Widget> Function(BuildContext context) builder;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) => UnsavedChangesGuard(
      hasChanges: draft.hasChanges,
      saving: saving,
      child: Scaffold(
        backgroundColor: AmansiColors.surfaceMuted,
        appBar: AmansiAppBar(title: title, actions: actions),
        body: AbsorbPointer(
          absorbing: saving,
          child: ListView(padding: const EdgeInsets.all(AmansiSpacing.m), children: builder(context)),
        ),
        bottomNavigationBar: BottomActionBar(
          child: ActionButton(
            label: AppLocalizations.of(context).saveAction,
            loading: saving,
            onPressed: draft.isComplete && draft.hasChanges ? onSave : null,
          ),
        ),
      ),
    ),
  );
}
