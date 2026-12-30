import 'auth_token_store.dart';

const _longestWait = Duration(seconds: 5);

Future<void> endSession({
  required AuthTokenStore tokens,
  Future<void> Function()? stopAlerts,
  Future<void> Function(String accessToken)? logOut,
}) async {
  if (stopAlerts != null) await _attempt(stopAlerts);
  final accessToken = await tokens.readAccessToken();
  if (accessToken != null && logOut != null) await _attempt(() => logOut(accessToken));
  await tokens.clear();
}

Future<void> _attempt(Future<void> Function() step) async {
  try {
    await step().timeout(_longestWait);
  } on Exception {
    return;
  }
}
