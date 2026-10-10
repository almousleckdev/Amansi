import 'package:flutter/foundation.dart';

import '../crash_reporter.dart';

class FakeCrashReporter implements CrashReporter {
  final List<Object> flutterErrors = [];
  final List<Object> errors = [];
  String? identity;

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details, {required bool fatal}) async {
    flutterErrors.add(details.exception);
  }

  @override
  Future<void> recordError(Object error, StackTrace stack, {required bool fatal}) async {
    errors.add(error);
  }

  @override
  Future<void> identify(String? accountId) async {
    identity = accountId;
  }
}
