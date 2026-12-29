import '../api_actor.dart';
import '../auth_token_store.dart';

class FakeAuthTokenStore extends AuthTokenStore {
  FakeAuthTokenStore({this.accessToken, this.refreshToken}) : super(actor: ApiActor.customer);

  String? accessToken;
  String? refreshToken;

  @override
  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}
