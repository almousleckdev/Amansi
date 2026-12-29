import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/rider_vehicle.dart';
import 'application_document_card.dart';
import 'application_section.dart';
import 'required_documents.dart';

class ApplicationDocumentsSection extends StatelessWidget {
  const ApplicationDocumentsSection({
    super.key,
    required this.vehicle,
    required this.documentUrls,
    required this.pickedPaths,
    required this.uploadingType,
    required this.correcting,
    required this.onUpload,
  });

  final RiderVehicle? vehicle;
  final Map<String, String> documentUrls;
  final Map<String, String> pickedPaths;
  final String? uploadingType;
  final bool correcting;
  final ValueChanged<String>? onUpload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.applicationDocumentsSection,
      children: [
        for (final type in RequiredDocuments.typesFor(vehicle))
          _card(type, correcting ? l10n.resubmitDocumentMissing : l10n.documentToAdd, missingIsProblem: correcting),
        for (final type in RequiredDocuments.optionalFor(vehicle)) _card(type, l10n.documentOptional),
      ],
    );
  }

  static AmansiIconData _iconFor(String type) => switch (type) {
    'PROFILE_PHOTO' => AmansiIcons.profile,
    'NATIONAL_ID_FRONT' || 'NATIONAL_ID_BACK' => AmansiIcons.idCard,
    'LICENSE_FRONT' => AmansiIcons.card,
    RequiredDocuments.insurance => AmansiIcons.shield,
    _ => AmansiIcons.document,
  };

  Widget _card(String type, String missingLabel, {bool missingIsProblem = false}) {
    final upload = onUpload;
    return ApplicationDocumentCard(
      key: ValueKey('document_$type'),
      type: type,
      icon: _iconFor(type),
      url: documentUrls[type],
      pickedPath: pickedPaths[type],
      uploading: uploadingType == type,
      missingLabel: missingLabel,
      missingIsProblem: missingIsProblem,
      onTap: upload == null ? null : () => upload(type),
    );
  }
}
