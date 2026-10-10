import 'set_password_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../core/network/api_error_localizer.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../widgets/document_path_picker.dart';
import 'document_requirement.dart';

class DocumentsStep extends ConsumerStatefulWidget {
  const DocumentsStep({super.key, required this.vehicleType});

  final String vehicleType;

  @override
  ConsumerState<DocumentsStep> createState() => _DocumentsStepState();
}

class _DocumentsStepState extends ConsumerState<DocumentsStep> {
  final Map<String, bool> _uploadedDocs = {};

  List<DocumentRequirement> _requirements(AppLocalizations l10n) {
    final list = [
      DocumentRequirement('PROFILE_PHOTO', l10n.onbDocPhoto, l10n.onbDocPhotoHint),
      DocumentRequirement('NATIONAL_ID_FRONT', l10n.onbDocIdFront, l10n.onbDocIdFrontHint),
      DocumentRequirement('NATIONAL_ID_BACK', l10n.onbDocIdBack, l10n.onbDocIdBackHint),
      DocumentRequirement('LICENSE_FRONT', l10n.onbDocLicenseFront, l10n.onbDocLicenseFrontHint),
      DocumentRequirement('LICENSE_BACK', l10n.onbDocLicenseBack, l10n.onbDocLicenseBackHint),
    ];

    if (widget.vehicleType != 'BICYCLE') {
      list.add(DocumentRequirement('VEHICLE_REGISTRATION', l10n.onbDocRegistration, l10n.onbDocRegistrationHint));
      list.add(DocumentRequirement('INSURANCE', l10n.onbDocInsurance, l10n.onbDocInsuranceHint, required: false));
    }

    return list;
  }

  Future<void> _pickAndUpload(String docId) async {
    final filePath = await const DocumentPathPicker().pick(context);
    if (filePath == null) return;

    await ref.read(riderOnboardingProvider.notifier).uploadDocument(docId, filePath);
    if (!mounted) return;
    if (ref.read(riderOnboardingProvider).error != null) return;
    setState(() {
      _uploadedDocs[docId] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(riderOnboardingProvider);

    bool allRequiredUploaded = true;
    for (var req in _requirements(l10n)) {
      if (req.required && _uploadedDocs[req.id] != true) {
        allRequiredUploaded = false;
        break;
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AmansiAppBar(backgroundColor: Colors.white),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                children: [
                  const SizedBox(height: 12),
                  Text(
                    l10n.onbDocsTitle,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.onbDocsIntro, style: TextStyle(color: AmansiColors.textMuted)),
                  const SizedBox(height: 32),

                  if (authState.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        localizeApiError(context, authState.error!),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),

                  ..._requirements(l10n).map((req) => _buildDocCard(req)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  label: l10n.onbContinue,
                  loading: authState.isLoading,
                  onPressed: allRequiredUploaded
                      ? () {
                          Navigator.of(
                            context,
                          ).pushReplacement(MaterialPageRoute(builder: (_) => const SetPasswordStep()));
                        }
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocCard(DocumentRequirement req) {
    final isUploaded = _uploadedDocs[req.id] == true;
    final isUploading =
        ref.watch(riderOnboardingProvider).isLoading &&
        ref.watch(riderOnboardingProvider).successEvent?.contains(req.id) == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isUploaded ? AmansiColors.primary : Colors.grey.shade300),
      ),
      child: AmansiListTile(
        title: Text(req.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(req.description, style: const TextStyle(fontSize: 12)),
        trailing: isUploading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
            : isUploaded
            ? const AmansiIcon(AmansiIcons.done, color: AmansiColors.primary)
            : const AmansiIcon(AmansiIcons.upload, color: Colors.grey),
        onTap: isUploading ? null : () => _pickAndUpload(req.id),
      ),
    );
  }
}
