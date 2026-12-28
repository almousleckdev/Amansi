import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../support/data/support_category.dart';
import '../../../support/presentation/screens/report_issue_screen.dart';
import '../../data/driver_self_profile_dto.dart';
import '../../data/self_profile_changes.dart';
import '../providers/profile_photo_picker_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/self_profile_provider.dart';
import '../widgets/profile_form_field.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _province = TextEditingController();
  final _city = TextEditingController();
  final _color = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyRelationship = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _emergencyAddress = TextEditingController();
  bool _filled = false;
  bool _saving = false;
  bool _uploading = false;
  bool _submitted = false;

  List<TextEditingController> get _all => [
    _province,
    _city,
    _color,
    _emergencyName,
    _emergencyRelationship,
    _emergencyPhone,
    _emergencyAddress,
  ];

  @override
  void dispose() {
    for (final controller in _all) {
      controller.dispose();
    }
    super.dispose();
  }

  void _fill(DriverSelfProfileDto profile) {
    if (_filled) return;
    _filled = true;
    _province.text = profile.province ?? '';
    _city.text = profile.city ?? '';
    _color.text = profile.vehicleColor ?? '';
    _emergencyName.text = profile.emergencyName ?? '';
    _emergencyRelationship.text = profile.emergencyRelationship ?? '';
    _emergencyPhone.text = profile.emergencyPhone ?? '';
    _emergencyAddress.text = profile.emergencyAddress ?? '';
  }

  bool get _valid =>
      _province.text.trim().isNotEmpty &&
      _city.text.trim().isNotEmpty &&
      _emergencyName.text.trim().isNotEmpty &&
      _emergencyRelationship.text.trim().isNotEmpty &&
      _emergencyPhone.text.trim().isNotEmpty;

  String? _required(AppLocalizations l10n, TextEditingController controller) =>
      _submitted && controller.text.trim().isEmpty ? l10n.requiredFieldMessage : null;

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (!_valid) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateSelfProfile(
            SelfProfileChanges(
              province: _province.text.trim(),
              city: _city.text.trim(),
              vehicleColor: _color.text.trim(),
              emergencyName: _emergencyName.text.trim(),
              emergencyRelationship: _emergencyRelationship.text.trim(),
              emergencyPhone: _emergencyPhone.text.trim(),
              emergencyAddress: _emergencyAddress.text.trim(),
            ),
          );
      ref.invalidate(selfProfileProvider);
      ref.invalidate(profileProvider);
      if (!mounted) return;
      showAmansiMessage(context, l10n.profileSavedMessage, tone: AmansiMessageTone.success);
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      }
    }
  }

  Future<void> _changePhoto() async {
    final l10n = AppLocalizations.of(context);
    final path = await ref.read(profilePhotoPickerProvider)(context);
    if (path == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      await ref.read(profileRepositoryProvider).replacePhoto(path);
      ref.invalidate(selfProfileProvider);
      ref.invalidate(profileProvider);
      if (mounted) showAmansiMessage(context, l10n.photoUpdatedMessage, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.m),
          ...children,
        ],
      ),
    );
  }

  Widget _readOnlyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AmansiColors.textMuted)),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  String _vehicleSummary(AppLocalizations l10n, DriverSelfProfileDto profile) {
    final type = switch (profile.vehicleType) {
      'BICYCLE' => l10n.vehicleBicycle,
      'MOTORCYCLE' => l10n.vehicleMotorcycle,
      'CAR' => l10n.vehicleCar,
      _ => '',
    };
    final plate = profile.plateNumber;
    return plate == null || plate.isEmpty ? type : l10n.vehicleSummary(type, plate);
  }

  Widget _form(AppLocalizations l10n, DriverSelfProfileDto profile, String phone) {
    return ListView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        Center(
          child: AmansiTappable(
            onTap: _uploading ? null : _changePhoto,
            child: Column(
              children: [
                AmansiAvatar(imageUrl: profile.profilePhotoUrl, size: 88, backgroundColor: AmansiColors.surfaceMuted),
                const SizedBox(height: AmansiSpacing.s),
                _uploading
                    ? const ShimmerLine(width: 100)
                    : Text(
                        l10n.profilePhotoChangeAction,
                        style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w600),
                      ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AmansiSpacing.l),
        _section(l10n.profileLocationTitle, [
          ProfileFormField(
            label: l10n.provinceLabel,
            controller: _province,
            errorText: _required(l10n, _province),
            onChanged: (_) => setState(() {}),
          ),
          ProfileFormField(
            label: l10n.cityLabel,
            controller: _city,
            errorText: _required(l10n, _city),
            onChanged: (_) => setState(() {}),
          ),
        ]),
        _section(l10n.profileVehicleTitle, [ProfileFormField(label: l10n.vehicleColorLabel, controller: _color)]),
        _section(l10n.emergencyContactTitle, [
          ProfileFormField(
            label: l10n.emergencyNameLabel,
            controller: _emergencyName,
            errorText: _required(l10n, _emergencyName),
            onChanged: (_) => setState(() {}),
          ),
          ProfileFormField(
            label: l10n.emergencyRelationshipLabel,
            controller: _emergencyRelationship,
            errorText: _required(l10n, _emergencyRelationship),
            onChanged: (_) => setState(() {}),
          ),
          ProfileFormField(
            label: l10n.emergencyPhoneLabel,
            controller: _emergencyPhone,
            keyboardType: TextInputType.phone,
            errorText: _required(l10n, _emergencyPhone),
            onChanged: (_) => setState(() {}),
          ),
          ProfileFormField(label: l10n.emergencyAddressLabel, controller: _emergencyAddress),
        ]),
        AmansiButton(label: l10n.saveAction, loading: _saving, onPressed: _saving ? null : _save),
        const AmansiDivider(spacing: AmansiSpacing.l),
        _section(l10n.checkedInfoTitle, [
          _readOnlyRow(l10n.checkedNameLabel, profile.fullName),
          _readOnlyRow(l10n.checkedPhoneLabel, phone),
          _readOnlyRow(l10n.checkedVehicleLabel, _vehicleSummary(l10n, profile)),
          const SizedBox(height: AmansiSpacing.xs),
          Text(l10n.checkedInfoNote, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4)),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(
            label: l10n.requestChangeAction,
            secondary: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ReportIssueScreen(
                  category: SupportCategory.other,
                  title: l10n.requestChangeTitle,
                  hint: l10n.requestChangeHint,
                ),
              ),
            ),
          ),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(selfProfileProvider);
    final phone = ref.watch(profileProvider).valueOrNull?.phoneNumber ?? '';
    return RiderPage(
      title: l10n.editProfileTitle,
      showBack: true,
      body: profile.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(selfProfileProvider)),
        data: (value) {
          _fill(value);
          return _form(l10n, value, phone);
        },
      ),
    );
  }
}
