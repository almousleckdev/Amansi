
import 'package:amansi_crash/amansi_crash.dart';
import 'package:amansi_crash/testing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a framework error and an uncaught error both reach the reporter', () {
    final reporter = FakeCrashReporter();
    final originalFlutter = FlutterError.onError;
    final originalDispatcher = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = originalFlutter;
      PlatformDispatcher.instance.onError = originalDispatcher;
    });
    FlutterError.onError = (_) {};

    CrashReporting.install(reporter);
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('widget failed')));
    final handled = PlatformDispatcher.instance.onError!(ArgumentError('async failed'), StackTrace.current);

    expect(reporter.flutterErrors.single, isA<StateError>());
    expect(reporter.errors.single, isA<ArgumentError>());
    expect(handled, isTrue);
  });

  test('the previous error handler still runs', () {
    final reporter = FakeCrashReporter();
    final seen = <Object>[];
    final originalFlutter = FlutterError.onError;
    final originalDispatcher = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = originalFlutter;
      PlatformDispatcher.instance.onError = originalDispatcher;
    });
    FlutterError.onError = (details) => seen.add(details.exception);

    CrashReporting.install(reporter);
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('kept')));

    expect(seen, hasLength(1));
  });
}
