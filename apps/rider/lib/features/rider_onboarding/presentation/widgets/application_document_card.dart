import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/widgets/document_label.dart';
import 'application_document_preview.dart';

class ApplicationDocumentCard extends StatelessWidget {
  const ApplicationDocumentCard({
    super.key,
    required this.type,
    required this.icon,
    required this.url,
    required this.pickedPath,
    required this.uploading,
    required this.missingLabel,
    required this.missingIsProblem,
    required this.onTap,
  });

  final String type;
  final AmansiIconData icon;
  final String? url;
  final String? pickedPath;
  final bool uploading;
  final String missingLabel;
  final bool missingIsProblem;
  final VoidCallback? onTap;

  bool get _uploaded => url != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = DocumentLabel.of(l10n, type);
    final status = _uploaded ? l10n.resubmitDocumentUploaded : missingLabel;
    return Semantics(
      button: true,
      label: '$title, $status',
      excludeSemantics: true,
      onTap: onTap,
      child: AmansiTappable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
          decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              ApplicationDocumentPreview(icon: icon, url: url, pickedPath: pickedPath, uploading: uploading),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AmansiColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        color: missingIsProblem && !_uploaded ? AmansiColors.danger : AmansiColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              AmansiIcon(_uploaded ? AmansiIcons.edit : AmansiIcons.add, color: AmansiColors.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
