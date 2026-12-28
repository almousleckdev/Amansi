import 'package:rider_app/core/network/api_client.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/rider_onboarding/data/auth_response.dart';
import 'package:rider_app/features/rider_onboarding/data/driver_auth_repository.dart';

class FailingDriverAuthRepository extends DriverAuthRepository {
  FailingDriverAuthRepository(this.error) : super(ApiClient(baseUrl: 'http://unused.invalid'));

  final ApiException error;

  @override
  Future<void> requestOtp(String phoneNumber) async => throw error;

  @override
  Future<AuthResponse> verifyOtp(String phoneNumber, String code) async => throw error;

  @override
  Future<AuthResponse> loginWithPassword(String phoneNumber, String password) async => throw error;
}
