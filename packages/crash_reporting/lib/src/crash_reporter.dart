import 'package:flutter/foundation.dart';

abstract interface class CrashReporter {
  Future<void> recordFlutterError(FlutterErrorDetails details, {required bool fatal});

  Future<void> recordError(Object error, StackTrace stack, {required bool fatal});

  Future<void> identify(String? accountId);
}
