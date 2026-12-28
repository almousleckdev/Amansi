import 'package:user_app/features/user_auth/data/social_provider.dart';
import 'package:user_app/features/user_auth/data/social_sign_in_service.dart';

class FakeSocialSignInService implements SocialSignInService {
  FakeSocialSignInService({this.error});

  final Object? error;

  @override
  Future<String> idTokenFrom(SocialProvider provider) async {
    if (error != null) throw error!;
    return '${provider.name}-id-token';
  }
}
