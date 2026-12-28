import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/home/presentation/widgets/home_map.dart';

import '../../support/dispatch_json.dart';
import '../../support/fake_driver_map.dart';
import '../../support/fake_location_service.dart';
import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  PresenceDto onlinePresence({bool withPosition = true}) =>
      PresenceDto.fromJson(presenceJson(availability: 'ONLINE_AVAILABLE', withPosition: withPosition));

  PresenceDto offlinePresence() =>
      PresenceDto.fromJson(presenceJson(availability: 'OFFLINE', reachable: false, withPosition: false));

  testWidgets('falls back to the last server-reported position before a live fix arrives', (tester) async {
    await app.pump(tester, HomeMap(presence: onlinePresence(), offer: null));

    final driver = renderedMaps.last.driver;
    expect(driver?.latitude, 12.64);
    expect(driver?.longitude, -8.0);
  });

  testWidgets('shows the rider marker at the live GPS fix once one arrives while online', (tester) async {
    await app.pump(tester, HomeMap(presence: onlinePresence(), offer: null));

    app.location.positions.add(fixAt(12.70, -8.10));
    await tester.pump(const Duration(milliseconds: 50));

    final driver = renderedMaps.last.driver;
    expect(driver?.latitude, 12.70);
    expect(driver?.longitude, -8.10);
  });

  testWidgets('the rider marker moves in real time as new fixes stream in', (tester) async {
    await app.pump(tester, HomeMap(presence: onlinePresence(), offer: null));

    app.location.positions.add(fixAt(12.70, -8.10));
    await tester.pump(const Duration(milliseconds: 50));
    expect(renderedMaps.last.driver?.latitude, 12.70);

    app.location.positions.add(fixAt(12.71, -8.11));
    await tester.pump(const Duration(milliseconds: 50));
    expect(renderedMaps.last.driver?.latitude, 12.71);
    expect(renderedMaps.last.driver?.longitude, -8.11);
  });

  testWidgets('shows no rider marker and starts no GPS stream while offline', (tester) async {
    await app.pump(tester, HomeMap(presence: offlinePresence(), offer: null));

    expect(renderedMaps.last.driver, isNull);
    expect(app.location.streamStarts, 0);
  });
}
