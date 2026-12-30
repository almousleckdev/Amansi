import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/location/location_permission_status.dart';
import 'package:rider_app/core/location/tracking_mode.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/location_heartbeat.dart';
import 'package:rider_app/features/dispatch/presentation/providers/location_problem.dart';
import 'package:rider_app/features/dispatch/presentation/providers/location_problem_provider.dart';
import 'package:rider_app/features/dispatch/presentation/providers/presence_controller.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/fake_location_service.dart';
import '../../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  int reports() => app.repository.calls.where((call) => call.startsWith('reportLocation')).length;

  void setPresence(String availability) {
    app.repository.presenceState = PresenceDto.fromJson(presenceJson(availability: availability));
  }

  ProviderContainer start(FakeAsync async) {
    final container = app.container();
    container.listen(locationHeartbeatProvider, (_, _) {});
    container.listen(presenceProvider, (_, _) {});
    async.flushMicrotasks();
    return container;
  }

  group('idle', () {
    test('an offline driver sends no location', () {
      fakeAsync((async) {
        setPresence('OFFLINE');
        start(async);

        async.elapse(const Duration(minutes: 5));

        expect(reports(), 0);
        expect(app.location.streamStarts, 0);
      });
    });

    test('an idle online driver sends the location about every 30 seconds', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        start(async);

        async.elapse(const Duration(seconds: 29));
        expect(reports(), 1);
        async.elapse(const Duration(seconds: 2));
        expect(reports(), 2);
        async.elapse(const Duration(seconds: 60));
        expect(reports(), 4);
        expect(app.repository.calls, contains('reportLocation:12.64,-8.0'));
      });
    });

    test('an idle online driver runs the background stream in idle mode with the online notice', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        start(async);

        expect(app.location.streamStarts, 1);
        expect(app.location.lastMode, TrackingMode.idle);
        expect(app.location.lastNotice!.title, 'Vous êtes en ligne');
      });
    });

    test('an idle driver who moves 50 metres or more is sent at once', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        start(async);
        async.elapse(const Duration(seconds: 2));
        final afterStart = reports();

        app.location.positions.add(fixAt(12.6405, -8.0, second: 3));
        async.flushMicrotasks();

        expect(reports(), afterStart + 1);
      });
    });

    test('an idle driver who moves less than 50 metres waits for the next beat', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        start(async);
        async.elapse(const Duration(seconds: 2));
        final afterStart = reports();

        app.location.positions.add(fixAt(12.6402, -8.0, second: 3));
        async.flushMicrotasks();

        expect(reports(), afterStart);
      });
    });

    test('stops sending once the driver goes offline', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        final container = start(async);
        async.elapse(const Duration(seconds: 31));
        expect(reports(), 2);

        container.read(presenceProvider.notifier).goOffline();
        async.flushMicrotasks();
        async.elapse(const Duration(minutes: 5));

        expect(reports(), 2);
      });
    });

    test('an already online driver is asked for the location permission and reports right away', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        app.location.permission = LocationPermissionStatus.denied;
        start(async);

        expect(app.location.requests, 1);
        expect(reports(), 1);
      });
    });

    test('an online driver who refuses the location permission is taken offline', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        app.location.permission = LocationPermissionStatus.denied;
        app.location.permissionAfterRequest = LocationPermissionStatus.denied;
        start(async);

        expect(app.repository.calls, contains('goOffline'));
        expect(reports(), 0);
      });
    });

    test('a phone that cannot find its position this time just tries again at the next beat', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        app.location.currentPositionError = Exception('no fix');
        start(async);
        async.elapse(const Duration(seconds: 31));
        expect(reports(), 0);

        app.location.currentPositionError = null;
        async.elapse(const Duration(seconds: 30));

        expect(reports(), 1);
      });
    });
  });

  group('during a delivery', () {
    test('the position stream runs with the notice that explains the background service', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);

        expect(app.location.streamStarts, 1);
        expect(app.location.lastMode, TrackingMode.delivery);
        expect(app.location.lastNotice, isNotNull);
        expect(app.location.lastNotice!.title, 'Livraison en cours');
        expect(app.location.lastNotice!.text, contains('Naddina'));
      });
    });

    test('a driver on a delivery sends a position every 4 seconds from the stream', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        final afterStart = reports();

        for (var second = 1; second <= 12; second++) {
          app.location.positions.add(fixAt(12.65 + second / 1000, -8.0, second: second));
          async.elapse(const Duration(seconds: 1));
        }

        expect(reports() - afterStart, 3);
        expect(app.repository.reportedFixes.last.latitude, closeTo(12.65 + 0.011, 0.0011));
      });
    });

    test('the position sent is the stream fix, not a new reading of the phone', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        final samplesAtStart = app.location.samples;

        app.location.positions.add(fixAt(12.7, -8.2, second: 3));
        async.elapse(const Duration(seconds: 4));

        expect(app.location.samples, samplesAtStart);
        expect(app.repository.calls, contains('reportLocation:12.7,-8.2'));
      });
    });

    test('when the stream goes quiet the phone is read again so the position never goes stale', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        final samplesAtStart = app.location.samples;

        async.elapse(const Duration(seconds: 13));

        expect(app.location.samples, greaterThan(samplesAtStart));
        expect(reports(), greaterThanOrEqualTo(3));
      });
    });

    test('a poor fix is dropped and a good one is sent at the next beat', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        async.elapse(const Duration(seconds: 5));
        final before = reports();

        app.location.positions.add(fixAt(12.9, -8.9, accuracy: 200, second: 6));
        async.elapse(const Duration(seconds: 4));
        expect(app.repository.calls, isNot(contains('reportLocation:12.9,-8.9')));

        app.location.positions.add(fixAt(12.66, -8.0, accuracy: 6, second: 9));
        async.elapse(const Duration(seconds: 4));

        expect(app.repository.calls, contains('reportLocation:12.66,-8.0'));
        expect(reports(), greaterThan(before));
      });
    });

    test(
      'a rider in a poor-signal place is not lost: a 100 meter fix is sent once nothing better went out for 45 seconds',
      () {
        fakeAsync((async) {
          setPresence('ON_DELIVERY');
          var now = testNow;
          final container = ProviderContainer(
            overrides: [...app.overrides, clockProvider.overrideWithValue(() => now)],
          );
          addTearDown(container.dispose);
          container.listen(locationHeartbeatProvider, (_, _) {});
          container.listen(presenceProvider, (_, _) {});
          async.flushMicrotasks();

          now = testNow.add(const Duration(seconds: 10));
          app.location.positions.add(fixAt(12.77, -8.0, accuracy: 80, second: 10));
          async.elapse(const Duration(seconds: 4));
          expect(app.repository.calls, isNot(contains('reportLocation:12.77,-8.0')));

          now = testNow.add(const Duration(seconds: 50));
          app.location.positions.add(fixAt(12.78, -8.0, accuracy: 80, second: 50));
          async.elapse(const Duration(seconds: 4));

          expect(app.repository.calls, contains('reportLocation:12.78,-8.0'));
        });
      },
    );

    test('a fix worse than 100 meters is never sent, however long nothing better went out', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        var now = testNow;
        final container = ProviderContainer(overrides: [...app.overrides, clockProvider.overrideWithValue(() => now)]);
        addTearDown(container.dispose);
        container.listen(locationHeartbeatProvider, (_, _) {});
        container.listen(presenceProvider, (_, _) {});
        async.flushMicrotasks();

        now = testNow.add(const Duration(minutes: 5));
        app.location.positions.add(fixAt(12.79, -8.0, accuracy: 250, second: 300));
        async.elapse(const Duration(seconds: 4));

        expect(app.repository.calls, isNot(contains('reportLocation:12.79,-8.0')));
      });
    });

    test('an older fix never goes out after a newer one', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        app.location.positions.add(fixAt(12.7, -8.0, second: 20));
        async.elapse(const Duration(seconds: 4));

        app.location.positions.add(fixAt(12.6, -8.0, second: 10));
        async.elapse(const Duration(seconds: 4));

        final latitudes = app.repository.reportedFixes.map((fix) => fix.latitude).toList();
        expect(latitudes, contains(12.7));
        expect(latitudes.skipWhile((value) => value != 12.7), isNot(contains(12.6)));
      });
    });

    test('a report that failed on the network is sent again about a second later', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        async.elapse(const Duration(seconds: 1));
        app.repository.failNextWith = const ApiException(kind: ApiErrorKind.network);
        app.location.positions.add(fixAt(12.71, -8.0, second: 3));

        async.elapse(const Duration(milliseconds: 3500));
        expect(app.repository.calls.where((call) => call == 'reportLocation:12.71,-8.0'), hasLength(1));
        async.elapse(const Duration(milliseconds: 1100));

        expect(app.repository.calls.where((call) => call == 'reportLocation:12.71,-8.0'), hasLength(2));
        expect(app.repository.reportedFixes.where((fix) => fix.latitude == 12.71), hasLength(1));
      });
    });

    test('a position the server refused as simulated is reported to the driver', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        final container = start(async);
        app.repository.failNextWith = const ApiException(
          kind: ApiErrorKind.domainRuleViolated,
          code: 'LOCATION_MOCKED',
        );

        app.location.positions.add(fixAt(12.71, -8.0, second: 2));
        async.elapse(const Duration(seconds: 5));

        expect(container.read(locationProblemProvider), LocationProblem.mockedLocation);
      });
    });

    test('a wrong phone clock is reported to the driver and clears once positions are accepted again', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        final container = start(async);
        app.repository.failNextWith = const ApiException(
          kind: ApiErrorKind.domainRuleViolated,
          code: 'LOCATION_CLOCK_SKEW',
        );
        app.location.positions.add(fixAt(12.71, -8.0, second: 2));
        async.elapse(const Duration(seconds: 5));
        expect(container.read(locationProblemProvider), LocationProblem.wrongPhoneClock);

        app.location.positions.add(fixAt(12.72, -8.0, second: 8));
        async.elapse(const Duration(seconds: 5));

        expect(container.read(locationProblemProvider), isNull);
      });
    });

    test('a driver the server says is offline refreshes the presence instead of retrying', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'DRIVER_OFFLINE');
        final presenceReads = app.repository.calls.where((call) => call == 'presence').length;

        app.location.positions.add(fixAt(12.71, -8.0, second: 2));
        async.elapse(const Duration(seconds: 5));

        expect(app.repository.calls.where((call) => call == 'presence').length, greaterThan(presenceReads));
      });
    });

    test('a stream that fails is started again after a few seconds', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        expect(app.location.streamStarts, 1);

        app.location.positions.addError(Exception('the service stopped'));
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 6));

        expect(app.location.streamStarts, 2);
      });
    });

    test('a stream that cannot start is retried instead of crashing', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        app.location.streamStartError = StateError('the background service may not start now');
        start(async);

        app.location.streamStartError = null;
        async.elapse(const Duration(seconds: 6));

        expect(app.location.streamStarts, 1);
      });
    });

    test('coming back to the app restarts the stream and sends a position right away', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        start(async);
        final startsBefore = app.location.streamStarts;
        final reportsBefore = reports();

        app.resumes.add(null);
        async.flushMicrotasks();

        expect(app.location.streamStarts, startsBefore + 1);
        expect(reports(), greaterThan(reportsBefore));
      });
    });

    test('coming back to the app also restarts the stream of an idle driver', () {
      fakeAsync((async) {
        setPresence('ONLINE_AVAILABLE');
        start(async);
        final reportsBefore = reports();

        app.resumes.add(null);
        async.flushMicrotasks();

        expect(app.location.streamStarts, 2);
        expect(app.location.lastMode, TrackingMode.idle);
        expect(reports(), greaterThan(reportsBefore));
      });
    });

    test('the stream returns to the idle mode when the delivery ends', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        final container = start(async);

        setPresence('ONLINE_AVAILABLE');
        container.read(presenceProvider.notifier).refresh();
        async.flushMicrotasks();

        expect(app.location.streamStarts, 2);
        expect(app.location.lastMode, TrackingMode.idle);
        expect(app.location.positions.hasListener, isTrue);
      });
    });

    test(
      'a delivery that starts while the app is in the background keeps the running stream until the app returns',
      () {
        fakeAsync((async) {
          setPresence('ONLINE_AVAILABLE');
          final container = start(async);
          app.inForeground = false;

          setPresence('ON_DELIVERY');
          container.read(presenceProvider.notifier).refresh();
          async.flushMicrotasks();
          expect(app.location.streamStarts, 1);
          expect(app.location.positions.hasListener, isTrue);
          final beforeBeats = reports();
          async.elapse(const Duration(seconds: 8));
          expect(reports(), greaterThanOrEqualTo(beforeBeats + 2));

          app.inForeground = true;
          app.resumes.add(null);
          async.flushMicrotasks();

          expect(app.location.streamStarts, 2);
          expect(app.location.lastMode, TrackingMode.delivery);
        });
      },
    );

    test('the stream stops when the driver goes offline', () {
      fakeAsync((async) {
        setPresence('ON_DELIVERY');
        final container = start(async);

        container.read(presenceProvider.notifier).goOffline();
        async.flushMicrotasks();
        final afterOffline = reports();
        async.elapse(const Duration(minutes: 1));

        expect(app.location.positions.hasListener, isFalse);
        expect(reports(), afterOffline);
      });
    });
  });
}
