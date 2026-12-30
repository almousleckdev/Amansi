import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'application_document_preview.dart';
import 'application_problem_spot.dart';
import 'strings/application_form_strings.dart';

class ApplicationDocumentCard extends StatelessWidget {
  const ApplicationDocumentCard({
    super.key,
    required this.title,
    required this.icon,
    required this.url,
    required this.pickedPath,
    required this.uploading,
    required this.missingLabel,
    required this.missingIsProblem,
    required this.onTap,
    bool? added,
  }) : _added = added ?? url != null;

  final String title;
  final AmansiIconData icon;
  final String? url;
  final String? pickedPath;
  final bool uploading;
  final String missingLabel;
  final bool missingIsProblem;
  final VoidCallback? onTap;
  final bool _added;

  @override
  Widget build(BuildContext context) {
    final isProblem = missingIsProblem && !_added;
    final status = _added ? ApplicationFormStrings.of(context).documentAdded : missingLabel;
    return ApplicationProblemSpot(
      present: isProblem,
      child: Semantics(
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
                        style: TextStyle(fontSize: 12, color: isProblem ? AmansiColors.danger : AmansiColors.textMuted),
                      ),
                    ],
                  ),
                ),
                AmansiIcon(_added ? AmansiIcons.edit : AmansiIcons.add, color: AmansiColors.primary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
