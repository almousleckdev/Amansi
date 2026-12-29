import 'package:dio/dio.dart';
import '../../../core/formatting/iso_date_format.dart';
import '../../../core/network/api_client.dart';
import 'auth_response.dart';
import 'driver_profile_dto.dart';
import 'rider_application.dart';

class DriverAuthRepository {
  DriverAuthRepository(this._client);

  final ApiClient _client;

  Future<void> requestOtp(String phoneNumber) async {
    await _client.post('/api/v1/driver/auth/otp/request', data: {'phoneNumber': phoneNumber});
  }

  Future<AuthResponse> verifyOtp(String phoneNumber, String code) async {
    final response = await _client.post(
      '/api/v1/driver/auth/otp/verify',
      data: {'phoneNumber': phoneNumber, 'code': code},
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthResponse> loginWithPassword(String phoneNumber, String password) async {
    final response = await _client.post(
      '/api/v1/driver/auth/password/login',
      data: {'phoneNumber': phoneNumber, 'password': password},
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> setPassword(String password, String token) async {
    await _client.post('/api/v1/driver/auth/password/set', data: {'password': password}, bearerToken: token);
  }

  Future<void> updatePersonalInfo(RiderApplication application, String token) async {
    await _client.put(
      '/api/v1/driver/profile/personal-info',
      data: {
        'firstName': application.firstName,
        'lastName': application.lastName,
        'province': application.province,
        'city': application.city,
        'dateOfBirth': formatIsoDate(application.dateOfBirth),
        'workType': application.workType,
        'gender': application.gender,
      },
      bearerToken: token,
    );
  }

  Future<void> updateVehicleInfo(
    String nationalIdNumber,
    String vehicleType,
    String? vehiclePlateNumber,
    String? vehicleColor,
    String token,
  ) async {
    await _client.put(
      '/api/v1/driver/profile/details',
      data: {
        'nationalIdNumber': nationalIdNumber,
        'vehicleType': vehicleType,
        'vehiclePlateNumber': vehiclePlateNumber,
        'vehicleColor': vehicleColor,
      },
      bearerToken: token,
    );
  }

  Future<void> updateEmergencyContact(
    String name,
    String relationship,
    String phone,
    String address,
    String token,
  ) async {
    await _client.put(
      '/api/v1/driver/profile/emergency-contact',
      data: {'name': name, 'relationship': relationship, 'phone': phone, 'address': address},
      bearerToken: token,
    );
  }

  Future<void> updateConsents(bool terms, bool privacy, bool codeOfConduct, bool goodStanding, String token) async {
    await _client.put(
      '/api/v1/driver/profile/consents',
      data: {'terms': terms, 'privacy': privacy, 'codeOfConduct': codeOfConduct, 'goodStanding': goodStanding},
      bearerToken: token,
    );
  }

  Future<void> submitProfile(String token) async {
    await _client.post('/api/v1/driver/profile/submit', bearerToken: token);
  }

  Future<DriverProfileDto> fetchProfile(String token) async {
    final response = await _client.get('/api/v1/driver/profile', bearerToken: token);
    return DriverProfileDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<String> uploadDocument(String type, String filePath, String token) async {
    final formData = FormData.fromMap({'file': await MultipartFile.fromFile(filePath)});

    try {
      final response = await _client.dio.post<dynamic>(
        '/api/v1/driver/profile/documents?type=$type',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return (response.data as Map<String, dynamic>)['url'] as String;
    } on DioException catch (e) {
      throw _client.mapError(e);
    }
  }

  Future<void> logout(String accessToken) async {
    await _client.post('/api/v1/driver/auth/logout', bearerToken: accessToken);
  }

  Future<void> deleteAccount(String onboardingToken, String password) async {
    await _client.post(
      '/api/v1/driver/auth/account/delete',
      data: {'password': password},
      bearerToken: onboardingToken,
    );
  }
}
