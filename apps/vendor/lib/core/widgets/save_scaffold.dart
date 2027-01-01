import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../forms/form_draft.dart';
import 'action_button.dart';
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
    this.saveLabel,
  });

  final String title;
  final FormDraft draft;
  final bool saving;
  final VoidCallback onSave;
  final List<Widget> Function(BuildContext context) builder;
  final List<Widget> actions;
  final String? saveLabel;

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
        bottomNavigationBar: AmansiBottomBar(
          child: ActionButton(
            label: saveLabel ?? AppLocalizations.of(context).saveAction,
            loading: saving,
            onPressed: draft.isComplete && draft.hasChanges ? onSave : null,
          ),
        ),
      ),
    ),
  );
}
