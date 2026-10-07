import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/location/geo_position.dart';
import 'package:rider_app/core/location/location_permission_status.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/location_heartbeat.dart';
import 'package:rider_app/features/dispatch/presentation/providers/presence_controller.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  int reports() => app.repository.calls.where((call) => call.startsWith('reportLocation')).length;

  void setPresence(String availability) {
    app.repository.presenceState = PresenceDto.fromJson(presenceJson(availability: availability));
  }

  Future<ProviderContainer> start(FakeAsync async) async {
    final container = app.container();
    container.listen(locationHeartbeatProvider, (_, _) {});
    container.listen(presenceProvider, (_, _) {});
    async.flushMicrotasks();
    return container;
  }

  test('an offline driver sends no location', () {
    fakeAsync((async) {
      setPresence('OFFLINE');
      start(async);

      async.elapse(const Duration(minutes: 5));

      expect(reports(), 0);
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

  test('a driver on a delivery sends the location about every 4 seconds', () {
    fakeAsync((async) {
      setPresence('ON_DELIVERY');
      start(async);

      async.elapse(const Duration(seconds: 33));

      expect(reports(), 9);
    });
  });

  test('stops sending once the driver goes offline', () {
    fakeAsync((async) {
      setPresence('ONLINE_AVAILABLE');
      final container = app.container();
      container.listen(locationHeartbeatProvider, (_, _) {});
      container.listen(presenceProvider, (_, _) {});
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 31));
      expect(reports(), 2);

      container.read(presenceProvider.notifier).goOffline();
      async.flushMicrotasks();
      async.elapse(const Duration(minutes: 5));

      expect(reports(), 2);
    });
  });

  test('a failed report is retried at the next beat without stopping the heartbeat', () {
    fakeAsync((async) {
      setPresence('ONLINE_AVAILABLE');
      start(async);
      async.elapse(const Duration(seconds: 1));
      app.repository.failNextWith = const ApiException(kind: ApiErrorKind.network);

      async.elapse(const Duration(seconds: 30));
      async.elapse(const Duration(seconds: 30));

      expect(reports(), 3);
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

  test('a driver on a delivery reports as soon as the phone moves, at most every 3 seconds', () {
    fakeAsync((async) {
      setPresence('ON_DELIVERY');
      start(async);
      final afterStart = reports();

      app.location.positions.add(const GeoPosition(latitude: 12.65, longitude: -8.01));
      async.flushMicrotasks();
      expect(reports(), afterStart + 1);
      expect(app.repository.calls, contains('reportLocation:12.65,-8.01'));

      app.location.positions.add(const GeoPosition(latitude: 12.651, longitude: -8.011));
      async.flushMicrotasks();
      expect(reports(), afterStart + 1);

      async.elapse(const Duration(seconds: 3));
      final before = reports();
      app.location.positions.add(const GeoPosition(latitude: 12.652, longitude: -8.012));
      async.flushMicrotasks();
      expect(reports(), before + 1);
      expect(app.repository.calls, contains('reportLocation:12.652,-8.012'));
    });
  });

  test('an idle online driver is not followed movement by movement', () {
    fakeAsync((async) {
      setPresence('ONLINE_AVAILABLE');
      start(async);
      final afterStart = reports();

      app.location.positions.add(const GeoPosition(latitude: 12.65, longitude: -8.01));
      async.flushMicrotasks();

      expect(reports(), afterStart);
    });
  });
}
