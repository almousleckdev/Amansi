import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/location/location_permission_status.dart';
import 'package:rider_app/features/dispatch/data/driver_availability.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/go_online_outcome.dart';
import 'package:rider_app/features/dispatch/presentation/providers/presence_controller.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() {
    app = RiderTestApp();
    app.repository.presenceState = PresenceDto.fromJson(
      presenceJson(availability: 'OFFLINE', reachable: false, withPosition: false),
    );
  });

  test('loads the presence from the server', () async {
    final container = app.container();

    final presence = await container.read(presenceProvider.future);

    expect(presence.availability, DriverAvailability.offline);
    expect(app.repository.calls, ['presence']);
  });

  test('goes online with the device position', () async {
    final container = app.container();
    await container.read(presenceProvider.future);

    final outcome = await container.read(presenceProvider.notifier).goOnline();

    expect(outcome, GoOnlineOutcome.online);
    expect(app.repository.calls, contains('goOnline:12.64,-8.0'));
    expect(container.read(presenceProvider).requireValue.isOnline, isTrue);
  });

  test('asks for the permission when it was not granted yet', () async {
    app.location
      ..permission = LocationPermissionStatus.denied
      ..permissionAfterRequest = LocationPermissionStatus.granted;
    final container = app.container();
    await container.read(presenceProvider.future);

    final outcome = await container.read(presenceProvider.notifier).goOnline();

    expect(app.location.requests, 1);
    expect(outcome, GoOnlineOutcome.online);
  });

  test('stays offline when the permission is refused', () async {
    app.location
      ..permission = LocationPermissionStatus.denied
      ..permissionAfterRequest = LocationPermissionStatus.denied;
    final container = app.container();
    await container.read(presenceProvider.future);

    final outcome = await container.read(presenceProvider.notifier).goOnline();

    expect(outcome, GoOnlineOutcome.permissionDenied);
    expect(app.repository.calls.where((call) => call.startsWith('goOnline')), isEmpty);
  });

  test('reports a permission blocked in the settings', () async {
    app.location
      ..permission = LocationPermissionStatus.deniedForever
      ..permissionAfterRequest = LocationPermissionStatus.deniedForever;
    final container = app.container();
    await container.read(presenceProvider.future);

    expect(await container.read(presenceProvider.notifier).goOnline(), GoOnlineOutcome.permissionBlocked);
  });

  test('does not go online while the phone location is switched off', () async {
    app.location.serviceEnabled = false;
    final container = app.container();
    await container.read(presenceProvider.future);

    expect(await container.read(presenceProvider.notifier).goOnline(), GoOnlineOutcome.locationServiceOff);
    expect(app.location.requests, 0);
  });

  test('goes offline', () async {
    app.repository.presenceState = PresenceDto.fromJson(presenceJson());
    final container = app.container();
    await container.read(presenceProvider.future);

    await container.read(presenceProvider.notifier).goOffline();

    expect(container.read(presenceProvider).requireValue.isOnline, isFalse);
  });
}
