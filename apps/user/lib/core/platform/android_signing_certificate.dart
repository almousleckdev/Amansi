import 'package:flutter/services.dart';

class AndroidSigningCertificate {
  const AndroidSigningCertificate();

  static const _channel = MethodChannel('com.amansi.user/app_signature');

  Future<String?> sha1() => _channel.invokeMethod<String>('sha1');
}
