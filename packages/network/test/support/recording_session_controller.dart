import 'package:amansi_network/amansi_network.dart';

class RecordingSessionController extends SavedSessionController {
  RecordingSessionController(this.tokens);

  @override
  final AuthTokenStore tokens;
  final List<String> steps = [];
  ApiException? refusal;

  @override
  Future<void> stopAlerts() async => steps.add('alerts');

  @override
  Future<void> logOut(String accessToken) async => steps.add('server:$accessToken');

  @override
  Future<void> eraseAccount(String password) async {
    if (refusal case final refusal?) throw refusal;
    steps.add('erase');
  }
}
