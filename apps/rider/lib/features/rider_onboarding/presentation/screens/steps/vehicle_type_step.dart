import 'documents_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../l10n/generated/app_localizations.dart';

import '../../../../../core/network/api_error_localizer.dart';
import '../../providers/rider_onboarding_provider.dart';
import '../../providers/rider_onboarding_state.dart';

class VehicleTypeStep extends ConsumerStatefulWidget {
  const VehicleTypeStep({super.key});

  @override
  ConsumerState<VehicleTypeStep> createState() => _VehicleTypeStepState();
}

class _VehicleTypeStepState extends ConsumerState<VehicleTypeStep> {
  String? _selectedVehicleType;
  final _plateController = TextEditingController();
  final _colorController = TextEditingController();
  final _nationalIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _plateController.addListener(() => setState(() {}));
    _colorController.addListener(() => setState(() {}));
    _nationalIdController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _plateController.dispose();
    _colorController.dispose();
    _nationalIdController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    await ref
        .read(riderOnboardingProvider.notifier)
        .submitVehicleInfo(
          _nationalIdController.text.trim(),
          _selectedVehicleType!,
          _plateController.text.trim().isEmpty ? null : _plateController.text.trim(),
          _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.successEvent == 'submitVehicleInfo') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();

        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => DocumentsStep(vehicleType: _selectedVehicleType!)));
      }
    });

    final authState = ref.watch(riderOnboardingProvider);

    bool needsPlateAndColor = _selectedVehicleType != null && _selectedVehicleType != 'BICYCLE';

    bool canSubmit =
        !authState.isLoading && _nationalIdController.text.trim().isNotEmpty && _selectedVehicleType != null;

    if (needsPlateAndColor) {
      canSubmit = canSubmit && _plateController.text.trim().isNotEmpty && _colorController.text.trim().isNotEmpty;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AmansiAppBar(backgroundColor: Colors.white),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      const Text(
                        'Vehicle & ID Information',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black),
                      ),
                      const SizedBox(height: 32),

                      if (authState.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Text(
                            localizeApiError(context, authState.error!),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),

                      AmansiTextField(controller: _nationalIdController, hintText: l10n.onbNationalId),
                      const SizedBox(height: 24),

                      Text(l10n.onbVehicleType, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 12),
                      _buildRadioOption('BICYCLE', l10n.vehicleBicycle),
                      _buildRadioOption('MOTORCYCLE', l10n.onbVehicleBike),
                      _buildRadioOption('CAR', l10n.vehicleCar),

                      if (needsPlateAndColor) ...[
                        const SizedBox(height: 24),
                        AmansiTextField(controller: _plateController, hintText: l10n.onbPlate),
                        const SizedBox(height: 16),
                        AmansiTextField(controller: _colorController, hintText: l10n.onbColor),
                      ],
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: AmansiButton(
                    label: l10n.onbContinue,
                    loading: authState.isLoading,
                    onPressed: canSubmit ? _handleSubmit : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption(String value, String title) {
    return AmansiSelectionTile(
      title: title,
      selected: _selectedVehicleType == value,
      multiple: false,
      onChanged: () => setState(() => _selectedVehicleType = value),
    );
  }
}
