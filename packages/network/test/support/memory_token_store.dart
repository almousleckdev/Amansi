import 'package:amansi_network/amansi_network.dart';

class MemoryTokenStore extends AuthTokenStore {
  MemoryTokenStore(this.accessToken) : super(actor: ApiActor.vendor);

  String? accessToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<void> clear() async => accessToken = null;
}
