
import 'package:flutter/foundation.dart';

import 'crash_reporter.dart';

class CrashReporting {
  const CrashReporting._();

  static void install(CrashReporter reporter) {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      reporter.recordFlutterError(details, fatal: true);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      reporter.recordError(error, stack, fatal: true);
      return true;
    };
  }
}
