import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/driver_profile_dto.dart';
import '../../data/rider_age_rule.dart';
import '../../data/rider_application.dart';
import '../../data/rider_vehicle.dart';
import '../providers/rider_application_provider.dart';
import '../providers/rider_application_state.dart';
import '../providers/rider_onboarding_provider.dart';
import '../screens/steps/set_password_step.dart';
import 'application_choice_field.dart';
import 'application_documents_section.dart';
import 'application_field_box.dart';
import 'application_section.dart';
import 'application_text_field.dart';
import 'application_vehicle_picker.dart';
import 'document_path_picker.dart';
import 'rejection_reason_card.dart';
import 'required_documents.dart';

class RiderApplicationForm extends ConsumerStatefulWidget {
  const RiderApplicationForm({
    super.key,
    required this.token,
    required this.profile,
    this.phoneNumber,
    this.correcting = false,
    this.picker = const DocumentPathPicker(),
  });

  final String token;
  final DriverProfileDto profile;
  final String? phoneNumber;
  final bool correcting;
  final DocumentPathPicker picker;

  @override
  ConsumerState<RiderApplicationForm> createState() => _RiderApplicationFormState();
}

class _RiderApplicationFormState extends ConsumerState<RiderApplicationForm> {
  static const _unspecified = '';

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
  late RiderVehicle? _vehicle = RiderVehicle.fromApi(widget.profile.vehicleType);
  late DateTime? _dateOfBirth = widget.profile.dateOfBirth;
  late String? _workType = widget.profile.workType;
  late String? _gender = widget.profile.gender;

  List<TextEditingController> get _alwaysRequired => [
    _firstName,
    _lastName,
    _province,
    _city,
    _emergencyName,
    _emergencyRelationship,
    _emergencyPhone,
    _nationalId,
  ];

  List<TextEditingController> get _motorisedOnly => [_plate, _color];

  bool get _motorised => _vehicle?.motorised ?? false;

  bool get _oldEnough {
    final dateOfBirth = _dateOfBirth;
    return dateOfBirth != null && RiderAgeRule.isOldEnough(dateOfBirth, ref.read(clockProvider)());
  }

  @override
  void initState() {
    super.initState();
    for (final controller in [..._alwaysRequired, ..._motorisedOnly]) {
      controller.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final controller in [..._alwaysRequired, ..._motorisedOnly]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _canSubmit(RiderApplicationState state, Set<String> uploaded) {
    final textFields = [..._alwaysRequired, if (_motorised) ..._motorisedOnly];
    return !state.busy &&
        _vehicle != null &&
        _oldEnough &&
        textFields.every((controller) => controller.text.trim().isNotEmpty) &&
        uploaded.containsAll(RequiredDocuments.typesFor(_vehicle));
  }

  Future<void> _upload(String type) async {
    final path = await widget.picker.pick(context);
    if (path == null || !mounted) return;
    await ref.read(riderApplicationProvider(widget.token).notifier).uploadDocument(type, path);
  }

  Future<void> _pickDateOfBirth(AppLocalizations l10n) async {
    final today = ref.read(clockProvider)();
    final picked = await showAmansiDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? RiderAgeRule.latestBirthDate(today),
      firstDate: DateTime(today.year - 100),
      lastDate: today,
      doneLabel: l10n.docPickExpiryDone,
    );
    if (picked != null && mounted) setState(() => _dateOfBirth = picked);
  }

  Future<void> _choose(String title, Map<String, String> labels, ValueChanged<String?> onChosen) async {
    final chosen = await showAmansiChoiceSheet<String>(
      context: context,
      title: title,
      cancelLabel: AppLocalizations.of(context).cancelAction,
      choices: [for (final entry in labels.entries) AmansiChoice(value: entry.key, label: entry.value)],
    );
    if (chosen != null && mounted) setState(() => onChosen(chosen == _unspecified ? null : chosen));
  }

  RiderApplication _application() => RiderApplication(
    firstName: _firstName.text.trim(),
    lastName: _lastName.text.trim(),
    province: _province.text.trim(),
    city: _city.text.trim(),
    dateOfBirth: _dateOfBirth!,
    workType: _workType,
    gender: _gender,
    emergencyName: _emergencyName.text.trim(),
    emergencyRelationship: _emergencyRelationship.text.trim(),
    emergencyPhone: _emergencyPhone.text.trim(),
    nationalIdNumber: _nationalId.text.trim(),
    vehicle: _vehicle!,
    plateNumber: _motorised ? _plate.text.trim() : null,
    vehicleColor: _motorised ? _color.text.trim() : null,
  );

  Future<void> _submit() async {
    final notifier = ref.read(riderApplicationProvider(widget.token).notifier);
    final navigator = Navigator.of(context);
    if (!widget.correcting) {
      final saved = await notifier.save(_application());
      if (saved && mounted) await navigator.push(MaterialPageRoute<void>(builder: (_) => const SetPasswordStep()));
      return;
    }
    final resubmitted = await notifier.resubmit(_application());
    if (!resubmitted || !mounted) return;
    ref.read(riderOnboardingProvider.notifier).markResubmitted();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(riderApplicationProvider(widget.token), (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showAmansiMessage(context, localizeApiError(context, next.error!), tone: AmansiMessageTone.error);
      }
    });
    final state = ref.watch(riderApplicationProvider(widget.token));
    final uploaded = {...widget.profile.documentUrls.keys, ...state.uploadedUrls.keys};

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AmansiSpacing.m,
          AmansiSpacing.s,
          AmansiSpacing.m,
          AmansiSpacing.l + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (widget.correcting) ...[
            const SizedBox(height: AmansiSpacing.s),
            RejectionReasonCard(title: l10n.resubmitReasonTitle, reason: widget.profile.statusReason),
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.resubmitIntro, style: const TextStyle(color: AmansiColors.textMuted, height: 1.4)),
          ],
          ApplicationSection(title: l10n.applicationBasicSection, children: _basicFields(l10n)),
          ApplicationDocumentsSection(
            vehicle: _vehicle,
            uploadedTypes: uploaded,
            uploadingType: state.uploadingDocument,
            correcting: widget.correcting,
            onUpload: state.busy ? null : _upload,
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(
            label: widget.correcting ? l10n.resubmitSubmitAction : l10n.onbContinue,
            pill: true,
            backgroundColor: AmansiColors.accent,
            foregroundColor: AmansiColors.textPrimary,
            loading: state.saving,
            onPressed: _canSubmit(state, uploaded) ? _submit : null,
          ),
        ],
      ),
    );
  }

  List<Widget> _basicFields(AppLocalizations l10n) {
    final phoneNumber = widget.phoneNumber;
    final dateOfBirth = _dateOfBirth;
    final locale = Localizations.localeOf(context).languageCode;
    final workTypes = {'FULL_TIME': l10n.workTypeFullTime, 'PART_TIME': l10n.workTypePartTime};
    final genders = {'FEMALE': l10n.genderFemale, 'MALE': l10n.genderMale, _unspecified: l10n.genderUnspecified};
    return [
      ApplicationTextField(controller: _firstName, hint: l10n.onbFirstName),
      ApplicationTextField(controller: _lastName, hint: l10n.onbLastName),
      if (phoneNumber != null)
        ApplicationFieldBox(
          child: Text(phoneNumber, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
        ),
      ApplicationTextField(controller: _province, hint: l10n.onbProvince),
      ApplicationTextField(controller: _city, hint: l10n.onbCity),
      ApplicationChoiceField(
        hint: l10n.applicationWorkType,
        value: workTypes[_workType],
        onTap: () => _choose(l10n.applicationWorkType, workTypes, (value) => _workType = value),
      ),
      ApplicationChoiceField(
        hint: l10n.applicationDateOfBirth,
        value: dateOfBirth == null ? null : DateFormat.yMMMd(locale).format(dateOfBirth),
        error: dateOfBirth == null || _oldEnough ? null : l10n.errorDriverUnderAge,
        onTap: () => _pickDateOfBirth(l10n),
      ),
      ApplicationChoiceField(
        hint: l10n.applicationGender,
        value: _gender == null ? null : genders[_gender],
        onTap: () => _choose(l10n.applicationGender, genders, (value) => _gender = value),
      ),
      ApplicationTextField(controller: _nationalId, hint: l10n.onbNationalId),
      ApplicationVehiclePicker(selected: _vehicle, onSelected: (vehicle) => setState(() => _vehicle = vehicle)),
      if (_motorised) ...[
        ApplicationTextField(controller: _plate, hint: l10n.onbPlate),
        ApplicationTextField(controller: _color, hint: l10n.onbColor),
      ],
      Text(l10n.onbEmergencyTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ApplicationTextField(controller: _emergencyName, hint: l10n.onbContactName),
      ApplicationTextField(controller: _emergencyRelationship, hint: l10n.onbRelationship),
      ApplicationTextField(controller: _emergencyPhone, hint: l10n.onbContactPhone, keyboardType: TextInputType.phone),
    ];
  }
}
