import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
      expect(reports(), 0);
      async.elapse(const Duration(seconds: 2));
      expect(reports(), 1);
      async.elapse(const Duration(seconds: 60));
      expect(reports(), 3);
      expect(app.repository.calls, contains('reportLocation:12.64,-8.0'));
    });
  });

  test('a driver on a delivery sends the location about every 8 seconds', () {
    fakeAsync((async) {
      setPresence('ON_DELIVERY');
      start(async);

      async.elapse(const Duration(seconds: 33));

      expect(reports(), 4);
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
      expect(reports(), 1);

      container.read(presenceProvider.notifier).goOffline();
      async.flushMicrotasks();
      async.elapse(const Duration(minutes: 5));

      expect(reports(), 1);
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

      expect(reports(), 2);
    });
  });
}
