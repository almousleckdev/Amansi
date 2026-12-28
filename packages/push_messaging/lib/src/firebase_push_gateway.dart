import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'push_gateway.dart';
import 'push_permission_status.dart';
import 'push_tap.dart';

class FirebasePushGateway implements PushGateway {
  FirebasePushGateway({FirebaseMessaging? messaging}) : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  Future<bool> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } on Exception {
      return false;
    }
  }

  @override
  Future<PushPermissionStatus> permissionStatus() async {
    try {
      final settings = await _messaging.getNotificationSettings();
      return switch (settings.authorizationStatus) {
        AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermissionStatus.granted,
        AuthorizationStatus.notDetermined => PushPermissionStatus.notDetermined,
        AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently => PushPermissionStatus.denied,
      };
    } on Exception {
      return PushPermissionStatus.denied;
    }
  }

  @override
  Future<String?> token() async {
    try {
      return await _messaging.getToken();
    } on Exception {
      return null;
    }
  }

  @override
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  @override
  Stream<PushTap> get taps async* {
    final initial = await _messaging.getInitialMessage();
    if (initial != null) yield _tapOf(initial);
    yield* FirebaseMessaging.onMessageOpenedApp.map(_tapOf);
  }

  @override
  Stream<PushTap> get arrivals =>
      FirebaseMessaging.onMessage.where((message) => !PushTap.isCall(message.data)).map(_tapOf);

  @override
  Stream<Map<String, dynamic>> get callArrivals =>
      FirebaseMessaging.onMessage.map((message) => message.data).where(PushTap.isCall);

  @override
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
    } on Exception {
      return;
    }
  }

  PushTap _tapOf(RemoteMessage message) =>
      PushTap.fromData(message.data, title: message.notification?.title, body: message.notification?.body);
}
