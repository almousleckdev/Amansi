import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'crash_reporter.dart';

class CrashlyticsReporter implements CrashReporter {
  CrashlyticsReporter({FirebaseCrashlytics? crashlytics}) : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;

  Future<void> configure({required bool enabled}) => _crashlytics.setCrashlyticsCollectionEnabled(enabled);

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details, {required bool fatal}) =>
      fatal ? _crashlytics.recordFlutterFatalError(details) : _crashlytics.recordFlutterError(details);

  @override
  Future<void> recordError(Object error, StackTrace stack, {required bool fatal}) =>
      _crashlytics.recordError(error, stack, fatal: fatal);

  @override
  Future<void> identify(String? accountId) => _crashlytics.setUserIdentifier(accountId ?? '');
}
