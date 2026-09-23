import 'documents_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_error_localizer.dart';
import '../../providers/rider_onboarding_provider.dart';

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
    await ref.read(riderOnboardingProvider.notifier).submitVehicleInfo(
      _nationalIdController.text.trim(),
      _selectedVehicleType!,
      _plateController.text.trim().isEmpty ? null : _plateController.text.trim(),
      _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.successEvent == 'submitVehicleInfo') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => DocumentsStep(vehicleType: _selectedVehicleType!),
          ),
        );

      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    
    bool needsPlateAndColor = _selectedVehicleType != null && _selectedVehicleType != 'BICYCLE';
    
    bool canSubmit = !authState.isLoading && 
      _nationalIdController.text.trim().isNotEmpty && 
      _selectedVehicleType != null;
      
    if (needsPlateAndColor) {
      canSubmit = canSubmit && 
        _plateController.text.trim().isNotEmpty && 
        _colorController.text.trim().isNotEmpty;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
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
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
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

                      AmansiTextField(
                        controller: _nationalIdController,
                        hintText: 'National ID Number',
                      ),
                      const SizedBox(height: 24),
                      
                      const Text('Vehicle Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 12),
                      _buildRadioOption('BICYCLE', 'Bicycle'),
                      _buildRadioOption('MOTORCYCLE', 'Motorcycle / Bike'),
                      _buildRadioOption('CAR', 'Car'),
                      
                      if (needsPlateAndColor) ...[
                        const SizedBox(height: 24),
                        AmansiTextField(
                          controller: _plateController,
                          hintText: 'License Plate Number',
                        ),
                        const SizedBox(height: 16),
                        AmansiTextField(
                          controller: _colorController,
                          hintText: 'Vehicle Color',
                        ),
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
                    label: 'Continue',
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
    return RadioListTile<String>(
      title: Text(title),
      value: value,
      groupValue: _selectedVehicleType,
      onChanged: (val) {
        setState(() {
          _selectedVehicleType = val;
        });
      },
      contentPadding: EdgeInsets.zero,
      activeColor: AmansiColors.primary,
    );
  }
}
