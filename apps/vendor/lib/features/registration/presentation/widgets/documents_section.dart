import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/document_picker_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/registration_document.dart';
import '../registration_draft.dart';

class DocumentsSection extends ConsumerWidget {
  const DocumentsSection({super.key, required this.draft});

  final RegistrationDraft draft;

  Future<void> _add(BuildContext context, WidgetRef ref, RegistrationDocument document) async {
    final path = await ref.read(documentPickerProvider).pick(context, allowPdf: document != RegistrationDocument.logo);
    if (path == null || !context.mounted) return;
    if (!draft.addDocument(document, path)) {
      showAmansiMessage(context, AppLocalizations.of(context).filesTooLargeMessage, tone: AmansiMessageTone.warning);
    }
  }

  String _title(AppLocalizations l10n, RegistrationDocument document) => switch (document) {
    RegistrationDocument.certificate => l10n.certificateLabel,
    RegistrationDocument.ownerIdFront => l10n.ownerIdFrontLabel,
    RegistrationDocument.ownerIdBack => l10n.ownerIdBackLabel,
    RegistrationDocument.logo => l10n.logoLabel,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final problems = ApplicationFieldProblems.of(context, shown: draft.problemsShown);
    return ApplicationSection(
      title: l10n.documentsSectionTitle,
      children: [
        for (final document in RegistrationDocument.values)
          ApplicationDocumentCard(
            key: ValueKey(document),
            title: _title(l10n, document),
            icon: document == RegistrationDocument.logo ? AmansiIcons.camera : AmansiIcons.document,
            url: null,
            pickedPath: draft.documents[document],
            added: draft.documents.containsKey(document),
            uploading: false,
            missingLabel: document.required ? problems.documentLabel(l10n.documentToAdd) : l10n.documentOptional,
            missingIsProblem: document.required && problems.shown,
            onTap: () => _add(context, ref, document),
          ),
      ],
    );
  }
}
