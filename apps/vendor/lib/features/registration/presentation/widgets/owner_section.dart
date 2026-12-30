import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/owner_id_type.dart';
import '../registration_draft.dart';

class OwnerSection extends StatelessWidget {
  const OwnerSection({super.key, required this.draft});

  final RegistrationDraft draft;

  String _label(AppLocalizations l10n, OwnerIdType type) => switch (type) {
    OwnerIdType.nationalId => l10n.nationalIdLabel,
    OwnerIdType.passport => l10n.passportLabel,
  };

  Future<void> _chooseIdType(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showAmansiChoiceSheet(
      context: context,
      title: l10n.ownerIdTypeHint,
      cancelLabel: l10n.cancelAction,
      choices: [for (final type in OwnerIdType.values) AmansiChoice(value: type, label: _label(l10n, type))],
    );
    if (chosen != null && context.mounted) draft.chooseOwnerIdType(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = draft.ownerIdType;
    return ApplicationSection(
      title: l10n.ownerSectionTitle,
      children: [
        ApplicationTextField(controller: draft.ownerName, hint: l10n.ownerNameHint),
        ApplicationChoiceField(
          hint: l10n.ownerIdTypeHint,
          value: type == null ? null : _label(l10n, type),
          onTap: () => _chooseIdType(context),
        ),
      ],
    );
  }
}
