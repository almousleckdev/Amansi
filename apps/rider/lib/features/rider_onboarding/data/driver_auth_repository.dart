import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class AuthResponse {
  final bool approved;
  final String? accessToken;
  final String? refreshToken;
  final String? statusToken;
  final String? status;
  final bool onboardingCompleted;
  final String? rejectionReason;

  AuthResponse({
    required this.approved,
    this.accessToken,
    this.refreshToken,
    this.statusToken,
    this.status,
    this.onboardingCompleted = false,
    this.rejectionReason,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      approved: json['approved'] as bool,
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      statusToken: json['statusToken'] as String?,
      status: json['status'] as String?,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      rejectionReason: json['rejectionReason'] as String?,
    );
  }
}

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
    await _client.post(
      '/api/v1/driver/auth/password/set',
      data: {'password': password},
      bearerToken: token,
    );
  }
  
  Future<void> updatePersonalInfo(String firstName, String lastName, String province, String city, String token) async {
    await _client.put(
      '/api/v1/driver/profile/personal-info',
      data: {
        'firstName': firstName,
        'lastName': lastName,
        'province': province,
        'city': city,
      },
      bearerToken: token,
    );
  }

  Future<void> updateVehicleInfo(String nationalIdNumber, String vehicleType, String? vehiclePlateNumber, String? vehicleColor, String token) async {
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
  
  Future<void> updateEmergencyContact(String name, String relationship, String phone, String address, String token) async {
    await _client.put(
      '/api/v1/driver/profile/emergency-contact',
      data: {
        'name': name,
        'relationship': relationship,
        'phone': phone,
        'address': address,
      },
      bearerToken: token,
    );
  }

  Future<void> updateConsents(bool terms, bool privacy, bool codeOfConduct, bool goodStanding, String token) async {
    await _client.put(
      '/api/v1/driver/profile/consents',
      data: {
        'terms': terms,
        'privacy': privacy,
        'codeOfConduct': codeOfConduct,
        'goodStanding': goodStanding,
      },
      bearerToken: token,
    );
  }
  
  Future<void> submitProfile(String token) async {
    await _client.post(
      '/api/v1/driver/profile/submit',
      bearerToken: token,
    );
  }
  
  Future<void> uploadDocument(String type, String filePath, String token) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });

    try {
      await _client.dio.post<dynamic>(
        '/api/v1/driver/profile/documents?type=$type',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _client.mapError(e);
    }
  }
}
