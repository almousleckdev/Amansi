import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/current_delivery_controller.dart';
import 'package:rider_app/features/dispatch/presentation/providers/dispatch_actions.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/rider_test_app.dart';

void main() {
  test('accepting or declining an offer stops the ringing at once', () async {
    final app = RiderTestApp();
    app.repository.offer = OfferDto.fromJson(offerJson());
    final container = app.container();

    await container.read(dispatchActionsProvider).declineOffer('offer-1');
    expect(app.alerts.stops, 1);

    await container.read(dispatchActionsProvider).acceptOffer('offer-1');
    expect(app.alerts.stops, 2);
  });

  test('an accept that failed looks for the delivery it may have created', () async {
    for (final error in const [
      ApiException(kind: ApiErrorKind.conflict, code: 'OFFER_NO_LONGER_AVAILABLE'),
      ApiException(kind: ApiErrorKind.network),
    ]) {
      final app = RiderTestApp();
      final container = app.container();
      container.listen(currentDeliveryProvider, (_, _) {});
      expect(await container.read(currentDeliveryProvider.future), isNull);
      app.repository
        ..delivery = DeliveryDto.fromJson(deliveryJson())
        ..failNextWith = error;

      await expectLater(container.read(dispatchActionsProvider).acceptOffer('offer-1'), throwsA(error));

      expect((await container.read(currentDeliveryProvider.future))?.id, 'delivery-1');
    }
  });
}
