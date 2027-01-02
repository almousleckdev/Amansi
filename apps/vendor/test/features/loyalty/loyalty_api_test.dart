import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/loyalty/data/api_loyalty_repository.dart';

void main() {
  late RecordingHttpAdapter server;
  late ApiLoyaltyRepository loyalty;

  setUp(() {
    server = RecordingHttpAdapter();
    loyalty = ApiLoyaltyRepository(server.client);
  });

  test('reads the card and its results', () async {
    server.nextResponse = {
      'programme': {
        'active': false,
        'visitsNeeded': 8,
        'minimumMinorUnits': 3000,
        'currency': 'XOF',
        'productId': 'riz',
        'dishName': 'Riz au gras',
      },
      'openCards': 38,
      'giftsGiven': 4,
    };
    final overview = await loyalty.overview();
    final programme = overview.programme!;

    expect(server.path, '/api/v1/vendor/loyalty');
    expect((programme.active, programme.visitsNeeded, programme.minimum), (false, 8, 3000));
    expect((programme.dishId, programme.dishName), ('riz', 'Riz au gras'));
    expect((overview.openCards, overview.giftsGiven), (38, 4));
  });

  test('a restaurant without a card has none', () async {
    server.nextResponse = {'programme': null, 'openCards': 0, 'giftsGiven': 0};
    expect((await loyalty.overview()).programme, isNull);
  });

  test('another dish takes the place of the gift', () async {
    await loyalty.replaceDish('riz', 'yassa');
    expect(server.path, '/api/v1/vendor/loyalty/dish-replacement');
  });
}
