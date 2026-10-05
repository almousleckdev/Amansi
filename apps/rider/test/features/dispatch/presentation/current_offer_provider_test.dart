import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/current_offer_provider.dart';
import 'package:rider_app/features/dispatch/presentation/providers/presence_controller.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  int polls() => app.repository.calls.where((call) => call == 'currentOffer').length;

  void startListening(FakeAsync async, ProviderContainer container) {
    container.listen(presenceProvider, (_, _) {});
    container.listen(currentOfferProvider, (_, _) {});
    async.elapse(const Duration(milliseconds: 1));
  }

  test('an online available driver polls for an offer every few seconds', () {
    fakeAsync((async) {
      app.repository.offer = OfferDto.fromJson(offerJson());
      final container = app.container();
      startListening(async, container);

      expect(container.read(currentOfferProvider).valueOrNull?.id, 'offer-1');
      expect(polls(), 1);
      async.elapse(const Duration(seconds: 9));
      expect(polls(), 3);
    });
  });

  test('a new offer shows up and a withdrawn one disappears', () {
    fakeAsync((async) {
      final container = app.container();
      startListening(async, container);
      expect(container.read(currentOfferProvider).valueOrNull, isNull);

      app.repository.offer = OfferDto.fromJson(offerJson(id: 'offer-2'));
      async.elapse(const Duration(seconds: 5));
      expect(container.read(currentOfferProvider).valueOrNull?.id, 'offer-2');

      app.repository.offer = null;
      async.elapse(const Duration(seconds: 5));
      expect(container.read(currentOfferProvider).valueOrNull, isNull);
    });
  });

  test('an offline driver does not poll', () {
    fakeAsync((async) {
      app.repository.presenceState = PresenceDto.fromJson(
        presenceJson(availability: 'OFFLINE', reachable: false, withPosition: false),
      );
      final container = app.container();
      startListening(async, container);

      async.elapse(const Duration(minutes: 1));

      expect(polls(), 0);
      expect(container.read(currentOfferProvider).valueOrNull, isNull);
    });
  });

  test('a driver on a delivery does not poll for another offer', () {
    fakeAsync((async) {
      app.repository.presenceState = PresenceDto.fromJson(presenceJson(availability: 'ON_DELIVERY'));
      final container = app.container();
      startListening(async, container);

      async.elapse(const Duration(minutes: 1));

      expect(polls(), 0);
    });
  });

  test('a failed poll is reported and the next poll recovers', () {
    fakeAsync((async) {
      app.repository.failNextWith = null;
      final container = app.container();
      container.listen(presenceProvider, (_, _) {});
      async.flushMicrotasks();
      container.listen(currentOfferProvider, (_, _) {});
      async.flushMicrotasks();
      app.repository.failNextWith = const ApiException(kind: ApiErrorKind.network);

      async.elapse(const Duration(seconds: 4));
      expect(container.read(currentOfferProvider).hasError, isTrue);

      app.repository.offer = OfferDto.fromJson(offerJson());
      async.elapse(const Duration(seconds: 4));
      expect(container.read(currentOfferProvider).valueOrNull?.id, 'offer-1');
    });
  });

  test('stops polling when nobody listens any more', () {
    fakeAsync((async) {
      final container = app.container();
      final presence = container.listen(presenceProvider, (_, _) {});
      final subscription = container.listen(currentOfferProvider, (_, _) {});
      async.flushMicrotasks();
      subscription.close();
      async.flushMicrotasks();
      final before = polls();

      async.elapse(const Duration(minutes: 1));

      expect(polls(), before);
      presence.close();
    });
  });
}
