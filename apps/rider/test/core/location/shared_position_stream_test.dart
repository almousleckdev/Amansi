import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/location/background_tracking_notice.dart';
import 'package:rider_app/core/location/geo_position.dart';
import 'package:rider_app/core/location/shared_position_stream.dart';
import 'package:rider_app/core/location/tracking_mode.dart';

import '../../support/fake_location_service.dart';

void main() {
  const notice = BackgroundTrackingNotice(title: 'title', text: 'text');
  late List<(TrackingMode, BackgroundTrackingNotice?)> opened;
  late List<StreamController<GeoPosition>> sources;
  late SharedPositionStream shared;

  setUp(() {
    opened = [];
    sources = [];
    shared = SharedPositionStream((mode, backgroundNotice) {
      opened.add((mode, backgroundNotice));
      final source = StreamController<GeoPosition>();
      sources.add(source);
      return source.stream;
    });
  });

  int running() => sources.where((source) => source.hasListener).length;

  test('a delivery replaces the idle settings even while a map is listening', () async {
    shared.listen(mode: TrackingMode.delivery).listen((_) {});
    final idle = shared.listen(mode: TrackingMode.idle, backgroundNotice: notice).listen((_) {});
    await pumpEventQueue();
    expect(opened.last, (TrackingMode.idle, notice));

    unawaited(idle.cancel());
    shared.listen(mode: TrackingMode.delivery, backgroundNotice: notice).listen((_) {});
    await pumpEventQueue();

    expect(opened, [(TrackingMode.idle, notice), (TrackingMode.delivery, notice)]);
    expect(running(), 1);
  });

  test('a map opened first does not keep the background service from starting', () async {
    shared.listen(mode: TrackingMode.delivery).listen((_) {});
    await pumpEventQueue();
    expect(opened, [(TrackingMode.delivery, null)]);

    shared.listen(mode: TrackingMode.delivery, backgroundNotice: notice).listen((_) {});
    await pumpEventQueue();

    expect(opened.last, (TrackingMode.delivery, notice));
    expect(running(), 1);
  });

  test('every listener receives each position', () async {
    final map = <GeoPosition>[];
    final tracker = <GeoPosition>[];
    shared.listen(mode: TrackingMode.delivery).listen(map.add);
    shared.listen(mode: TrackingMode.delivery, backgroundNotice: notice).listen(tracker.add);
    await pumpEventQueue();

    sources.last.add(fixAt(12.65, -8));
    await pumpEventQueue();

    expect(map, hasLength(1));
    expect(tracker, hasLength(1));
  });

  test('the map keeps its positions when tracking stops, and the last listener stops the phone', () async {
    final map = shared.listen(mode: TrackingMode.delivery).listen((_) {});
    final tracker = shared.listen(mode: TrackingMode.idle, backgroundNotice: notice).listen((_) {});
    await pumpEventQueue();

    unawaited(tracker.cancel());
    await pumpEventQueue();
    expect(opened.last, (TrackingMode.delivery, null));
    expect(running(), 1);

    unawaited(map.cancel());
    await pumpEventQueue();
    expect(running(), 0);
  });

  test('a phone that cannot start is reported to the listener instead of crashing', () async {
    final errors = <Object>[];
    SharedPositionStream(
      (_, _) => throw StateError('no location'),
    ).listen(mode: TrackingMode.delivery).listen((_) {}, onError: errors.add);
    await pumpEventQueue();

    expect(errors.single, isStateError);
  });

  test('a source that ends tells the tracker so it can start again', () async {
    var done = false;
    shared.listen(mode: TrackingMode.delivery, backgroundNotice: notice).listen((_) {}, onDone: () => done = true);
    await pumpEventQueue();

    unawaited(sources.last.close());
    await pumpEventQueue();

    expect(done, isTrue);
    expect(running(), 0);
  });
}
