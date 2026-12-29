import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/rider_onboarding/data/auth_response.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_auth_repository.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_profile_dto.dart';
import 'package:rider_app/features/rider_onboarding/data/rider_application.dart';

class FakeDriverAuthRepository implements DriverAuthRepository {
  DriverProfileDto profile = const DriverProfileDto(status: 'REJECTED', canResubmit: true, submitted: false);
  ApiException? profileError;
  ApiException? uploadError;
  ApiException? submitError;
  RiderApplication? savedApplication;
  final calls = <String>[];
  final uploads = <String>[];

  @override
  Future<void> logout(String accessToken) async {
    calls.add('logout');
  }

  @override
  Future<void> deleteAccount(String onboardingToken, String password) async {
    calls.add('deleteAccount');
  }

  @override
  Future<DriverProfileDto> fetchProfile(String token) async {
    final error = profileError;
    if (error != null) throw error;
    return profile;
  }

  @override
  Future<String> uploadDocument(String type, String filePath, String token) async {
    final error = uploadError;
    if (error != null) throw error;
    uploads.add(type);
    return 'https://files.example/$type-new.jpg';
  }

  @override
  Future<void> updatePersonalInfo(RiderApplication application, String token) async {
    savedApplication = application;
    calls.add('personal:${application.firstName} ${application.lastName}');
  }

  @override
  Future<void> updateEmergencyContact(
    String name,
    String relationship,
    String phone,
    String address,
    String token,
  ) async {
    calls.add('emergency:$name');
  }

  @override
  Future<void> updateVehicleInfo(
    String nationalIdNumber,
    String vehicleType,
    String? vehiclePlateNumber,
    String? vehicleColor,
    String token,
  ) async {
    calls.add('vehicle:$vehicleType:$nationalIdNumber');
  }

  @override
  Future<void> submitProfile(String token) async {
    final error = submitError;
    if (error != null) throw error;
    calls.add('submit');
  }

  @override
  Future<void> requestOtp(String phoneNumber) async {}

  @override
  Future<AuthResponse> verifyOtp(String phoneNumber, String code) async => throw UnimplementedError();

  @override
  Future<AuthResponse> loginWithPassword(String phoneNumber, String password) async => throw UnimplementedError();

  @override
  Future<void> setPassword(String password, String token) async {}

  @override
  Future<void> updateConsents(bool terms, bool privacy, bool codeOfConduct, bool goodStanding, String token) async {}
}
