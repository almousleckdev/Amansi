import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/driver_auth_repository.dart';
import '../../data/rider_application.dart';
import 'rider_application_state.dart';

class RiderApplicationNotifier extends AutoDisposeFamilyNotifier<RiderApplicationState, String> {
  @override
  RiderApplicationState build(String token) => const RiderApplicationState();

  DriverAuthRepository get _repository => ref.read(driverAuthRepositoryProvider);

  Future<void> uploadDocument(String type, String filePath) async {
    state = state.copyWith(uploadingDocument: type, clearError: true);
    try {
      final url = await _repository.uploadDocument(type, filePath, arg);
      state = state.copyWith(
        uploadedUrls: {...state.uploadedUrls, type: url},
        pickedPaths: {...state.pickedPaths, type: filePath},
        clearUploading: true,
      );
    } on ApiException catch (error) {
      state = state.copyWith(clearUploading: true, error: error);
    } catch (_) {
      state = state.copyWith(clearUploading: true, error: const ApiException(kind: ApiErrorKind.unknown));
    }
  }

  Future<bool> save(RiderApplication application) => _run(() => _saveDetails(application));

  Future<bool> resubmit(RiderApplication application) => _run(() async {
    await _saveDetails(application);
    await _repository.submitProfile(arg);
  });

  Future<void> _saveDetails(RiderApplication application) async {
    await _repository.updatePersonalInfo(application, arg);
    await _repository.updateEmergencyContact(
      application.emergencyName,
      application.emergencyRelationship,
      application.emergencyPhone,
      '',
      arg,
    );
    await _repository.updateVehicleInfo(
      application.nationalIdNumber,
      application.vehicle.apiValue,
      application.plateNumber,
      application.vehicleColor,
      arg,
    );
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = state.copyWith(saving: true, clearError: true);
    try {
      await action();
      state = state.copyWith(saving: false);
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(saving: false, error: error);
    } catch (_) {
      state = state.copyWith(saving: false, error: const ApiException(kind: ApiErrorKind.unknown));
    }
    return false;
  }
}
