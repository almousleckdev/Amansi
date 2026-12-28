import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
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
}
