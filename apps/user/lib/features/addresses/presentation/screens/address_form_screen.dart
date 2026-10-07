import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/recipient_gender.dart';
import '../../data/address_dto.dart';
import '../../data/lat_lng.dart';
import '../providers/address_list_provider.dart';
import '../recipient_gender_label.dart';
import '../providers/selected_address_provider.dart';
import '../widgets/address_label.dart';
import 'picked_location.dart';
import 'location_search_screen.dart';

class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.existing});

  final AddressDto? existing;

  bool get isEditing => existing != null;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  late double _latitude = widget.existing?.latitude ?? 12.6392;
  late double _longitude = widget.existing?.longitude ?? -8.0029;
  late final _recipientNameController = TextEditingController(
    text: widget.existing?.recipientName ?? '',
  );
  late final _recipientPhoneController = TextEditingController(
    text: localDigitsOf(widget.existing?.recipientPhone),
  );
  late final _landmarkController = TextEditingController(
    text: widget.existing?.landmark ?? '',
  );
  late final _customLabelController = TextEditingController(
    text: widget.existing != null && _initialLabelKind == AddressLabel.custom
        ? widget.existing!.label
        : '',
  );
  late final _streetController = TextEditingController(
    text: widget.existing?.street ?? '',
  );
  late final _neighborhoodController = TextEditingController(
    text: widget.existing?.neighborhood ?? '',
  );
  late final _cityController = TextEditingController(
    text: widget.existing?.city ?? '',
  );
  late final _buildingDetailsController = TextEditingController(
    text: widget.existing?.buildingDetails ?? '',
  );
  late final _deliveryNoteController = TextEditingController(
    text: widget.existing?.deliveryNote ?? '',
  );
  late AddressLabel _labelKind = _initialLabelKind;
  late RecipientGender? _recipientGender = widget.existing?.recipientGender;
  late bool _locationChosen = widget.existing != null;
  bool _saving = false;
  String? _errorText;

  AddressLabel get _initialLabelKind {
    final label = widget.existing?.label;
    if (label == null) return AddressLabel.home;
    if (label == 'Home') return AddressLabel.home;
    if (label == 'Office') return AddressLabel.office;
    return AddressLabel.custom;
  }

  @override
  void initState() {
    super.initState();
    _recipientPhoneController.addListener(_handleFieldChanged);
  }

  void _handleFieldChanged() => setState(() {});

  @override
  void dispose() {
    _recipientPhoneController.removeListener(_handleFieldChanged);
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    _landmarkController.dispose();
    _customLabelController.dispose();
    _streetController.dispose();
    _neighborhoodController.dispose();
    _cityController.dispose();
    _buildingDetailsController.dispose();
    _deliveryNoteController.dispose();
    super.dispose();
  }

  bool get _isValid {
    final landmark = _landmarkController.text.trim();
    final recipientName = _recipientNameController.text.trim();
    final customLabel = _customLabelController.text.trim();
    return recipientName.isNotEmpty &&
        recipientName.length <= 100 &&
        isValidLocalPhoneDigits(_recipientPhoneController.text.trim()) &&
        landmark.length >= 3 &&
        landmark.length <= 200 &&
        _streetController.text.trim().length <= 200 &&
        _neighborhoodController.text.trim().length <= 100 &&
        _cityController.text.trim().length <= 100 &&
        _buildingDetailsController.text.trim().length <= 200 &&
        _deliveryNoteController.text.trim().length <= 200 &&
        (_labelKind != AddressLabel.custom ||
            (customLabel.isNotEmpty && customLabel.length <= 50));
  }

  String _resolvedLabel(AppLocalizations l10n) {
    switch (_labelKind) {
      case AddressLabel.home:
        return 'Home';
      case AddressLabel.office:
        return 'Office';
      case AddressLabel.custom:
        return _customLabelController.text.trim();
    }
  }

  String? _orNull(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  void _onPicked(PickedLocation picked) {
    setState(() {
      _locationChosen = true;
      _latitude = picked.latitude;
      _longitude = picked.longitude;
      if (picked.street != null) _streetController.text = picked.street!;
      if (picked.neighborhood != null) {
        _neighborhoodController.text = picked.neighborhood!;
      }
      if (picked.city != null) _cityController.text = picked.city!;
    });
  }

  Future<void> _openLocationSearch() async {
    final l10n = AppLocalizations.of(context);
    final result = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute<PickedLocation>(
        builder: (_) => LocationSearchScreen(
          title: widget.isEditing
              ? l10n.editAddressTitle
              : l10n.newAddressTitle,
          initial: LatLng(latitude: _latitude, longitude: _longitude),
          autoLocate:
              !widget.isEditing &&
              ref.read(envConfigProvider).useDeviceLocation,
          locationService: ref.read(locationServiceProvider),
          placeService: ref.read(placeAutocompleteServiceProvider),
        ),
      ),
    );
    if (result != null) _onPicked(result);
  }

  String _locationSummary(AppLocalizations l10n) {
    final parts = [
      _streetController.text.trim(),
      _neighborhoodController.text.trim(),
      _cityController.text.trim(),
    ].where((part) => part.isNotEmpty);
    if (parts.isEmpty) return l10n.locationPinnedLabel;
    return parts.join(', ');
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _errorText = null;
    });

    final repository = ref.read(addressRepositoryProvider);
    try {
      final AddressDto saved;
      if (widget.isEditing) {
        saved = await repository.update(
          addressId: widget.existing!.id,
          label: _resolvedLabel(l10n),
          latitude: _latitude,
          longitude: _longitude,
          landmark: _landmarkController.text.trim(),
          deliveryNote: _orNull(_deliveryNoteController),
          recipientName: _recipientNameController.text.trim(),
          recipientPhone: toE164(_recipientPhoneController.text.trim()),
          recipientGender: _recipientGender,
          street: _orNull(_streetController),
          neighborhood: _orNull(_neighborhoodController),
          city: _orNull(_cityController),
          buildingDetails: _orNull(_buildingDetailsController),
        );
      } else {
        saved = await repository.create(
          label: _resolvedLabel(l10n),
          latitude: _latitude,
          longitude: _longitude,
          landmark: _landmarkController.text.trim(),
          deliveryNote: _orNull(_deliveryNoteController),
          recipientName: _recipientNameController.text.trim(),
          recipientPhone: toE164(_recipientPhoneController.text.trim()),
          recipientGender: _recipientGender,
          street: _orNull(_streetController),
          neighborhood: _orNull(_neighborhoodController),
          city: _orNull(_cityController),
          buildingDetails: _orNull(_buildingDetailsController),
        );
      }
      ref.invalidate(addressListProvider);
      if (mounted) setState(() => _saving = false);
      if (!widget.isEditing && mounted) {
        final setActive = await showAmansiConfirmationDialog(
          context: context,
          title: l10n.setActiveAddressTitle,
          content: l10n.setActiveAddressContent,
          confirmText: l10n.setActiveAddressConfirm,
          cancelText: l10n.setActiveAddressCancel,
        );
        if (setActive) {
          await ref.read(selectedAddressProvider.notifier).select(saved);
        }
      }
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      setState(() {
        _saving = false;
        _errorText = error.code == 'CONFLICT'
            ? l10n.addressLimitReached
            : localizeApiError(context, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AmansiAppBar(
        title: widget.isEditing ? l10n.editAddressTitle : l10n.newAddressTitle,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Column(
          children: [
            AmansiTappable(
              onTap: _openLocationSearch,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AmansiSpacing.m,
                  vertical: AmansiSpacing.m,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AmansiColors.primary),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _locationChosen
                            ? _locationSummary(l10n)
                            : l10n.selectDeliveryAddressAction,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AmansiColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const AmansiIcon(
                      AmansiIcons.chevronRight,
                      color: AmansiColors.primary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              label: l10n.landmarkHint,
              hintText: l10n.landmarkHint,
              controller: _landmarkController,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Wrap(
              spacing: AmansiSpacing.s,
              children: [
                AmansiChip(
                  label: l10n.labelHome,
                  selected: _labelKind == AddressLabel.home,
                  onPressed: () =>
                      setState(() => _labelKind = AddressLabel.home),
                ),
                AmansiChip(
                  label: l10n.labelOffice,
                  selected: _labelKind == AddressLabel.office,
                  onPressed: () =>
                      setState(() => _labelKind = AddressLabel.office),
                ),
                AmansiChip(
                  label: l10n.labelCustom,
                  selected: _labelKind == AddressLabel.custom,
                  onPressed: () =>
                      setState(() => _labelKind = AddressLabel.custom),
                ),
              ],
            ),
            if (_labelKind == AddressLabel.custom) ...[
              const SizedBox(height: AmansiSpacing.m),
              AmansiTextField(
                hintText: l10n.customLabelHint,
                controller: _customLabelController,
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              label: l10n.recipientNameHint,
              hintText: l10n.recipientNameHint,
              controller: _recipientNameController,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AmansiSpacing.m),
            PhoneNumberField(
              controller: _recipientPhoneController,
              placeholder: l10n.recipientPhoneHint,
              showCountryCode: false,
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              l10n.recipientGenderLabel,
              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Wrap(
              spacing: AmansiSpacing.s,
              children: [
                for (final gender in RecipientGender.values)
                  AmansiChip(
                    label: recipientGenderLabel(l10n, gender),
                    selected: _recipientGender == gender,
                    onPressed: () => setState(
                      () => _recipientGender = _recipientGender == gender ? null : gender,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              hintText: l10n.streetHint,
              controller: _streetController,
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              hintText: l10n.neighborhoodHint,
              controller: _neighborhoodController,
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              hintText: l10n.cityHint,
              controller: _cityController,
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              hintText: l10n.buildingDetailsHint,
              controller: _buildingDetailsController,
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiTextField(
              hintText: l10n.deliveryNoteHint,
              controller: _deliveryNoteController,
            ),
            if (_errorText != null) ...[
              const SizedBox(height: AmansiSpacing.m),
              Text(_errorText!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: AmansiSpacing.l),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                label: l10n.saveAction,
                loading: _saving,
                onPressed: _isValid ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
