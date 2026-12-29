import 'package:rider_app/features/rider_onboarding/data/auth_response.dart';

import 'fake_driver_auth_repository.dart';

class SignedInDriverAuthRepository extends FakeDriverAuthRepository {
  SignedInDriverAuthRepository(this.response);

  final AuthResponse response;

  @override
  Future<AuthResponse> loginWithPassword(String phoneNumber, String password) async => response;
}
