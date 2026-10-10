import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/application_correction.dart';
import '../../data/driver_profile_dto.dart';
import '../providers/application_correction_provider.dart';
import '../providers/application_correction_state.dart';
import '../providers/rider_onboarding_provider.dart';
import 'correction_document_tile.dart';
import 'document_path_picker.dart';
import 'rejection_reason_card.dart';
import 'required_documents.dart';

class ApplicationCorrectionForm extends ConsumerStatefulWidget {
  const ApplicationCorrectionForm({
    super.key,
    required this.token,
    required this.profile,
    this.picker = const DocumentPathPicker(),
  });

  final String token;
  final DriverProfileDto profile;
  final DocumentPathPicker picker;

  @override
  ConsumerState<ApplicationCorrectionForm> createState() => _ApplicationCorrectionFormState();
}

class _ApplicationCorrectionFormState extends ConsumerState<ApplicationCorrectionForm> {
  late final _firstName = TextEditingController(text: widget.profile.firstName);
  late final _lastName = TextEditingController(text: widget.profile.lastName);
  late final _province = TextEditingController(text: widget.profile.province);
  late final _city = TextEditingController(text: widget.profile.city);
  late final _emergencyName = TextEditingController(text: widget.profile.emergencyContactName);
  late final _emergencyRelationship = TextEditingController(text: widget.profile.emergencyContactRelationship);
  late final _emergencyPhone = TextEditingController(text: widget.profile.emergencyContactPhone);
  late final _nationalId = TextEditingController(text: widget.profile.nationalIdNumber);
  late final _plate = TextEditingController(text: widget.profile.plateNumber);
  late final _color = TextEditingController(text: widget.profile.vehicleColor);
  late String? _vehicleType = widget.profile.vehicleType;

  List<TextEditingController> get _controllers => [
    _firstName,
    _lastName,
    _province,
    _city,
    _emergencyName,
    _emergencyRelationship,
    _emergencyPhone,
    _nationalId,
    _plate,
    _color,
  ];

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers) {
      controller.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _needsVehicleDetails => _vehicleType != null && _vehicleType != 'BICYCLE';

  Map<String, String> _documentUrls(ApplicationCorrectionState state) => {
    ...widget.profile.documentUrls,
    ...state.uploadedUrls,
  };

  bool _canSubmit(ApplicationCorrectionState state) {
    final textsFilled = [
      _firstName,
      _lastName,
      _province,
      _city,
      _emergencyName,
      _emergencyRelationship,
      _emergencyPhone,
      _nationalId,
    ].every((controller) => controller.text.trim().isNotEmpty);
    final vehicleFilled =
        _vehicleType != null &&
        (!_needsVehicleDetails || (_plate.text.trim().isNotEmpty && _color.text.trim().isNotEmpty));
    final urls = _documentUrls(state);
    final documentsComplete = RequiredDocuments.typesFor(_vehicleType).every(urls.containsKey);
    return !state.busy && textsFilled && vehicleFilled && documentsComplete;
  }

  Future<void> _upload(String type) async {
    final path = await widget.picker.pick(context);
    if (path == null) return;
    await ref.read(applicationCorrectionProvider(widget.token).notifier).uploadDocument(type, path);
  }

  Future<void> _resubmit() async {
    await ref
        .read(applicationCorrectionProvider(widget.token).notifier)
        .resubmit(
          ApplicationCorrection(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            province: _province.text.trim(),
            city: _city.text.trim(),
            emergencyName: _emergencyName.text.trim(),
            emergencyRelationship: _emergencyRelationship.text.trim(),
            emergencyPhone: _emergencyPhone.text.trim(),
            nationalIdNumber: _nationalId.text.trim(),
            vehicleType: _vehicleType!,
            plateNumber: _needsVehicleDetails ? _plate.text.trim() : null,
            vehicleColor: _needsVehicleDetails ? _color.text.trim() : null,
          ),
        );
  }

  String _documentTitle(AppLocalizations l10n, String type) => switch (type) {
    'PROFILE_PHOTO' => l10n.resubmitDocProfilePhoto,
    'NATIONAL_ID_FRONT' => l10n.resubmitDocIdFront,
    'NATIONAL_ID_BACK' => l10n.resubmitDocIdBack,
    'LICENSE_FRONT' => l10n.resubmitDocLicenseFront,
    'LICENSE_BACK' => l10n.resubmitDocLicenseBack,
    _ => l10n.resubmitDocVehicleRegistration,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(applicationCorrectionProvider(widget.token), (previous, next) {
      if (next.resubmitted && !(previous?.resubmitted ?? false)) {
        ref.read(riderOnboardingProvider.notifier).markResubmitted();
        Navigator.of(context).pop();
      }
    });
    final state = ref.watch(applicationCorrectionProvider(widget.token));
    final urls = _documentUrls(state);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                const SizedBox(height: 12),
                RejectionReasonCard(title: l10n.resubmitReasonTitle, reason: widget.profile.statusReason),
                const SizedBox(height: 16),
                Text(l10n.resubmitIntro, style: const TextStyle(color: AmansiColors.textMuted, height: 1.4)),
                const SizedBox(height: 24),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(localizeApiError(context, state.error!), style: const TextStyle(color: Colors.red)),
                  ),
                _section(l10n.resubmitPersonalSection),
                AmansiTextField(controller: _firstName, hintText: l10n.resubmitFirstName),
                const SizedBox(height: 12),
                AmansiTextField(controller: _lastName, hintText: l10n.resubmitLastName),
                const SizedBox(height: 12),
                AmansiTextField(controller: _province, hintText: l10n.resubmitProvince),
                const SizedBox(height: 12),
                AmansiTextField(controller: _city, hintText: l10n.resubmitCity),
                const SizedBox(height: 24),
                _section(l10n.resubmitEmergencySection),
                AmansiTextField(controller: _emergencyName, hintText: l10n.resubmitContactName),
                const SizedBox(height: 12),
                AmansiTextField(controller: _emergencyRelationship, hintText: l10n.resubmitContactRelationship),
                const SizedBox(height: 12),
                AmansiTextField(
                  controller: _emergencyPhone,
                  hintText: l10n.resubmitContactPhone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 24),
                _section(l10n.resubmitVehicleSection),
                AmansiTextField(controller: _nationalId, hintText: l10n.resubmitNationalId),
                const SizedBox(height: 12),
                for (final (value, label) in [
                  ('BICYCLE', l10n.resubmitVehicleBicycle),
                  ('MOTORCYCLE', l10n.resubmitVehicleMotorcycle),
                  ('CAR', l10n.resubmitVehicleCar),
                ])
                  AmansiSelectionTile(
                    title: label,
                    selected: _vehicleType == value,
                    multiple: false,
                    onChanged: () => setState(() => _vehicleType = value),
                  ),
                if (_needsVehicleDetails) ...[
                  const SizedBox(height: 12),
                  AmansiTextField(controller: _plate, hintText: l10n.resubmitPlate),
                  const SizedBox(height: 12),
                  AmansiTextField(controller: _color, hintText: l10n.resubmitColor),
                ],
                const SizedBox(height: 24),
                _section(l10n.resubmitDocumentsSection),
                for (final type in RequiredDocuments.typesFor(_vehicleType))
                  CorrectionDocumentTile(
                    title: _documentTitle(l10n, type),
                    statusLabel: urls.containsKey(type) ? l10n.resubmitDocumentUploaded : l10n.resubmitDocumentMissing,
                    actionLabel: urls.containsKey(type) ? l10n.resubmitDocumentReplace : l10n.resubmitDocumentUpload,
                    uploaded: urls.containsKey(type),
                    uploading: state.uploadingDocument == type,
                    onTap: () => _upload(type),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: l10n.resubmitSubmitAction,
                loading: state.saving,
                onPressed: _canSubmit(state) ? _resubmit : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
  );
}
