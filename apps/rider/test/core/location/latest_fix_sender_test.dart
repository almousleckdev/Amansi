import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/location/geo_position.dart';
import 'package:rider_app/core/location/latest_fix_sender.dart';
import 'package:rider_app/core/network/api_exception.dart';

import '../../support/fake_location_service.dart';

void main() {
  late List<GeoPosition> sent;
  late List<Object> rejected;
  late LatestFixSender sender;
  late List<Completer<void>> inFlight;
  late Object? failure;

  bool shouldRetry(Object error) => error is ApiException && error.kind == ApiErrorKind.network;

  LatestFixSender build({bool manual = false}) => LatestFixSender(
    send: (fix) async {
      sent.add(fix);
      if (manual) {
        final gate = Completer<void>();
        inFlight.add(gate);
        await gate.future;
      }
      final error = failure;
      if (error != null) throw error;
    },
    shouldRetry: shouldRetry,
    onRejected: rejected.add,
  );

  setUp(() {
    sent = [];
    rejected = [];
    inFlight = [];
    failure = null;
  });

  test('sends a fix right away', () {
    fakeAsync((async) {
      sender = build()..submit(fixAt(12.6, -8.0, second: 1));
      async.flushMicrotasks();

      expect(sent.map((fix) => fix.latitude), [12.6]);
    });
  });

  test('never sends an older fix after a newer one', () {
    fakeAsync((async) {
      sender = build()
        ..submit(fixAt(12.62, -8.0, second: 8))
        ..submit(fixAt(12.61, -8.0, second: 4));
      async.flushMicrotasks();

      expect(sent.map((fix) => fix.latitude), [12.62]);
    });
  });

  test('never sends the same fix twice', () {
    fakeAsync((async) {
      sender = build()..submit(fixAt(12.6, -8.0, second: 4));
      async.flushMicrotasks();
      sender.submit(fixAt(12.6, -8.0, second: 4));
      async.flushMicrotasks();

      expect(sent, hasLength(1));
    });
  });

  test('keeps only the newest fix while one is on its way', () {
    fakeAsync((async) {
      sender = build(manual: true)..submit(fixAt(12.60, -8.0, second: 1));
      async.flushMicrotasks();
      sender
        ..submit(fixAt(12.61, -8.0, second: 2))
        ..submit(fixAt(12.62, -8.0, second: 3))
        ..submit(fixAt(12.63, -8.0, second: 4));
      inFlight.first.complete();
      async.flushMicrotasks();
      inFlight.last.complete();
      async.flushMicrotasks();

      expect(sent.map((fix) => fix.latitude), [12.60, 12.63]);
    });
  });

  test('retries a failed fix with a growing delay', () {
    fakeAsync((async) {
      failure = const ApiException(kind: ApiErrorKind.network);
      sender = build()..submit(fixAt(12.6, -8.0, second: 1));
      async.flushMicrotasks();
      expect(sent, hasLength(1));

      async.elapse(const Duration(milliseconds: 999));
      expect(sent, hasLength(1));
      async.elapse(const Duration(milliseconds: 2));
      expect(sent, hasLength(2));

      async.elapse(const Duration(seconds: 2));
      expect(sent, hasLength(3));
      async.elapse(const Duration(seconds: 4));
      expect(sent, hasLength(4));
      async.elapse(const Duration(seconds: 4));
      expect(sent, hasLength(5));
    });
  });

  test('retries the newest fix, not the one that failed, when a newer one arrived meanwhile', () {
    fakeAsync((async) {
      failure = const ApiException(kind: ApiErrorKind.network);
      sender = build()..submit(fixAt(12.60, -8.0, second: 1));
      async.flushMicrotasks();
      failure = null;

      sender.submit(fixAt(12.61, -8.0, second: 5));
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 10));

      expect(sent.map((fix) => fix.latitude), [12.60, 12.61]);
    });
  });

  test('stops retrying once a send succeeds', () {
    fakeAsync((async) {
      failure = const ApiException(kind: ApiErrorKind.network);
      sender = build()..submit(fixAt(12.6, -8.0, second: 1));
      async.flushMicrotasks();
      failure = null;
      async.elapse(const Duration(seconds: 1, milliseconds: 10));
      final afterSuccess = sent.length;

      async.elapse(const Duration(minutes: 1));

      expect(sent, hasLength(afterSuccess));
    });
  });

  test('drops a fix the server refused and reports why, without retrying', () {
    fakeAsync((async) {
      failure = const ApiException(kind: ApiErrorKind.domainRuleViolated);
      sender = build()..submit(fixAt(12.6, -8.0, second: 1));
      async.flushMicrotasks();
      async.elapse(const Duration(minutes: 1));

      expect(sent, hasLength(1));
      expect(rejected.single, isA<ApiException>());
    });
  });

  test('goes on with the next fix after a refusal', () {
    fakeAsync((async) {
      failure = const ApiException(kind: ApiErrorKind.domainRuleViolated);
      sender = build()..submit(fixAt(12.60, -8.0, second: 1));
      async.flushMicrotasks();
      failure = null;

      sender.submit(fixAt(12.61, -8.0, second: 5));
      async.flushMicrotasks();

      expect(sent.map((fix) => fix.latitude), [12.60, 12.61]);
    });
  });

  test('sends nothing after being disposed, even with a retry waiting', () {
    fakeAsync((async) {
      failure = const ApiException(kind: ApiErrorKind.network);
      sender = build()..submit(fixAt(12.6, -8.0, second: 1));
      async.flushMicrotasks();

      sender.dispose();
      sender.submit(fixAt(12.7, -8.0, second: 9));
      async.elapse(const Duration(minutes: 1));

      expect(sent, hasLength(1));
    });
  });
}
