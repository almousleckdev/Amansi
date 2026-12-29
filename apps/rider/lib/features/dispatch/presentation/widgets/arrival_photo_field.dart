import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../rider_onboarding/presentation/widgets/application_document_preview.dart';

class ArrivalPhotoField extends StatelessWidget {
  const ArrivalPhotoField({super.key, required this.photoPath, required this.onTap});

  final String? photoPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = photoPath == null ? l10n.arrivalProofPhotoTake : l10n.arrivalProofPhotoRetake;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: AmansiTappable(
        onTap: onTap,
        child: Row(
          children: [
            ApplicationDocumentPreview(icon: AmansiIcons.camera, url: null, pickedPath: photoPath, uploading: false),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
