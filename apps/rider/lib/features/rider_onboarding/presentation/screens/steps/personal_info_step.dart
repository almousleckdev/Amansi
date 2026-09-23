import 'vehicle_type_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_error_localizer.dart';
import '../../providers/rider_onboarding_provider.dart';

class PersonalInfoStep extends ConsumerStatefulWidget {
  const PersonalInfoStep({super.key});
  
  

  @override
  ConsumerState<PersonalInfoStep> createState() => _PersonalInfoStepState();
}

class _PersonalInfoStepState extends ConsumerState<PersonalInfoStep> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _provinceController = TextEditingController();
  final _cityController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyRelationshipController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _firstNameController.addListener(() => setState(() {}));
    _lastNameController.addListener(() => setState(() {}));
    _provinceController.addListener(() => setState(() {}));
    _cityController.addListener(() => setState(() {}));
    _emergencyNameController.addListener(() => setState(() {}));
    _emergencyRelationshipController.addListener(() => setState(() {}));
    _emergencyPhoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _provinceController.dispose();
    _cityController.dispose();
    _emergencyNameController.dispose();
    _emergencyRelationshipController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    await ref.read(riderOnboardingProvider.notifier).submitPersonalInfo(
      _firstNameController.text.trim(),
      _lastNameController.text.trim(),
      _provinceController.text.trim(),
      _cityController.text.trim(),
      _emergencyNameController.text.trim(),
      _emergencyRelationshipController.text.trim(),
      _emergencyPhoneController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RiderOnboardingState>(riderOnboardingProvider, (previous, next) {
      if (next.successEvent == 'submitPersonalInfo') {
        ref.read(riderOnboardingProvider.notifier).clearSuccess();
        
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const VehicleTypeStep(), // Vehicle info first, then docs!
          ),
        );

      }
    });

    final authState = ref.watch(riderOnboardingProvider);
    // final l10n = AppLocalizations.of(context)!;
    
    final canSubmit = !authState.isLoading &&
        _firstNameController.text.trim().isNotEmpty &&
        _lastNameController.text.trim().isNotEmpty &&
        _provinceController.text.trim().isNotEmpty &&
        _cityController.text.trim().isNotEmpty &&
        _emergencyNameController.text.trim().isNotEmpty &&
        _emergencyRelationshipController.text.trim().isNotEmpty &&
        _emergencyPhoneController.text.trim().isNotEmpty;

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
                        'Personal Information',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please enter your first and last name exactly as they appear on your ID card or passport.',
                        style: TextStyle(color: AmansiColors.textMuted),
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
                        controller: _firstNameController,
                        hintText: 'First Name',
                      ),
                      const SizedBox(height: 16),
                      AmansiTextField(
                        controller: _lastNameController,
                        hintText: 'Last Name',
                      ),
                      const SizedBox(height: 16),
                      AmansiTextField(
                        controller: _provinceController,
                        hintText: 'Province',
                      ),
                      const SizedBox(height: 16),
                      AmansiTextField(
                        controller: _cityController,
                        hintText: 'City',
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Emergency Contact',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AmansiTextField(
                        controller: _emergencyNameController,
                        hintText: 'Contact Name',
                      ),
                      const SizedBox(height: 16),
                      AmansiTextField(
                        controller: _emergencyRelationshipController,
                        hintText: 'Relationship (e.g., Brother)',
                      ),
                      const SizedBox(height: 16),
                      AmansiTextField(
                        controller: _emergencyPhoneController,
                        hintText: 'Contact Phone Number',
                        keyboardType: TextInputType.phone,
                      ),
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
}
