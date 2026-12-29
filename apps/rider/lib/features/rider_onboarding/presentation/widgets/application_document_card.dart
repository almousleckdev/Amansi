import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/widgets/document_label.dart';
import 'application_document_slot.dart';

class ApplicationDocumentCard extends StatelessWidget {
  const ApplicationDocumentCard({
    super.key,
    required this.title,
    required this.icon,
    required this.types,
    required this.uploadedTypes,
    required this.uploadingType,
    required this.missingLabel,
    required this.missingIsProblem,
    required this.onUpload,
  });

  final String title;
  final AmansiIconData icon;
  final List<String> types;
  final Set<String> uploadedTypes;
  final String? uploadingType;
  final String missingLabel;
  final bool missingIsProblem;
  final ValueChanged<String>? onUpload;

  bool get _complete => uploadedTypes.containsAll(types);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final upload = onUpload;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
      decoration: BoxDecoration(
        color: Color.alphaBlend(AmansiColors.accent.withValues(alpha: 0.15), AmansiColors.surface),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final (index, type) in types.indexed) ...[
            ApplicationDocumentSlot(
              key: ValueKey('document_$type'),
              icon: icon,
              label: DocumentLabel.of(l10n, type),
              caption: types.length == 1 ? null : (index == 0 ? l10n.documentFrontSide : l10n.documentBackSide),
              uploaded: uploadedTypes.contains(type),
              uploading: uploadingType == type,
              onTap: upload == null ? null : () => upload(type),
            ),
            const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  _complete ? l10n.resubmitDocumentUploaded : missingLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: missingIsProblem && !_complete ? AmansiColors.danger : AmansiColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
