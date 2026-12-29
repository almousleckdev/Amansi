import 'package:flutter/services.dart';

class ApplePushEnvironment {
  const ApplePushEnvironment._();

  static const _channel = MethodChannel('amansi/calls');
  static const production = 'PRODUCTION';

  static Future<String> current() async => await _channel.invokeMethod<String>('pushEnvironment') ?? production;
}
