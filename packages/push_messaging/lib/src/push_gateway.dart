import 'push_permission_status.dart';
import 'push_tap.dart';

abstract class PushGateway {
  Future<bool> requestPermission();

  Future<PushPermissionStatus> permissionStatus();

  Future<String?> token();

  Stream<String> get tokenRefreshes;

  Stream<PushTap> get taps;

  Stream<PushTap> get arrivals;

  Future<void> deleteToken();
}
