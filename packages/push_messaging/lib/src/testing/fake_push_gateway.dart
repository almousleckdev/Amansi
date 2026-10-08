import 'dart:async';

import '../push_gateway.dart';
import '../push_tap.dart';

class FakePushGateway implements PushGateway {
  bool permission = true;
  String? currentToken = 'token-1';
  int deletedTokens = 0;
  final refreshController = StreamController<String>.broadcast();
  final tapController = StreamController<PushTap>.broadcast();
  final arrivalController = StreamController<PushTap>.broadcast();

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<String?> token() async => currentToken;

  @override
  Stream<String> get tokenRefreshes => refreshController.stream;

  @override
  Stream<PushTap> get taps => tapController.stream;

  @override
  Stream<PushTap> get arrivals => arrivalController.stream;

  @override
  Future<void> deleteToken() async {
    deletedTokens++;
  }
}
