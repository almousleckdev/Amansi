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
    required this.uploadedTypes,
    required this.uploadingType,
    required this.correcting,
    required this.onUpload,
  });

  final RiderVehicle? vehicle;
  final Set<String> uploadedTypes;
  final String? uploadingType;
  final bool correcting;
  final ValueChanged<String>? onUpload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final motorised = vehicle?.motorised ?? false;
    return ApplicationSection(
      title: l10n.applicationDocumentsSection,
      children: [
        _card(l10n, l10n.onbDocPhoto, AmansiIcons.profile, RequiredDocuments.profilePhoto),
        _card(l10n, l10n.documentIdentity, AmansiIcons.idCard, RequiredDocuments.identity),
        if (motorised) ...[
          _card(l10n, l10n.documentLicence, AmansiIcons.card, RequiredDocuments.licence),
          _card(l10n, l10n.onbDocRegistration, AmansiIcons.document, RequiredDocuments.registration),
          _card(l10n, l10n.onbDocInsurance, AmansiIcons.shield, const ['INSURANCE'], optional: true),
        ],
        _card(l10n, l10n.documentHealthCertificate, AmansiIcons.health, const ['HEALTH_CERTIFICATE'], optional: true),
      ],
    );
  }

  Widget _card(AppLocalizations l10n, String title, AmansiIconData icon, List<String> types, {bool optional = false}) {
    return ApplicationDocumentCard(
      title: title,
      icon: icon,
      types: types,
      uploadedTypes: uploadedTypes,
      uploadingType: uploadingType,
      missingLabel: optional ? l10n.documentOptional : (correcting ? l10n.resubmitDocumentMissing : l10n.documentToAdd),
      missingIsProblem: correcting && !optional,
      onUpload: onUpload,
    );
  }
}
