import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/application_correction.dart';
import 'application_correction_state.dart';

class ApplicationCorrectionNotifier extends AutoDisposeFamilyNotifier<ApplicationCorrectionState, String> {
  @override
  ApplicationCorrectionState build(String token) => const ApplicationCorrectionState();

  Future<void> uploadDocument(String type, String filePath) async {
    state = state.copyWith(uploadingDocument: type, clearError: true);
    try {
      final url = await ref.read(driverAuthRepositoryProvider).uploadDocument(type, filePath, arg);
      state = state.copyWith(uploadedUrls: {...state.uploadedUrls, type: url}, clearUploading: true);
    } on ApiException catch (error) {
      state = state.copyWith(clearUploading: true, error: error);
    } catch (_) {
      state = state.copyWith(clearUploading: true, error: const ApiException(kind: ApiErrorKind.unknown));
    }
  }

  Future<void> resubmit(ApplicationCorrection correction) async {
    state = state.copyWith(saving: true, clearError: true);
    final repository = ref.read(driverAuthRepositoryProvider);
    try {
      await repository.updatePersonalInfo(
        correction.firstName,
        correction.lastName,
        correction.province,
        correction.city,
        arg,
      );
      await repository.updateEmergencyContact(
        correction.emergencyName,
        correction.emergencyRelationship,
        correction.emergencyPhone,
        '',
        arg,
      );
      await repository.updateVehicleInfo(
        correction.nationalIdNumber,
        correction.vehicleType,
        correction.plateNumber,
        correction.vehicleColor,
        arg,
      );
      await repository.submitProfile(arg);
      state = state.copyWith(saving: false, resubmitted: true);
    } on ApiException catch (error) {
      state = state.copyWith(saving: false, error: error);
    } catch (_) {
      state = state.copyWith(saving: false, error: const ApiException(kind: ApiErrorKind.unknown));
    }
  }
}
