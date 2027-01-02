import '../../support/open_restaurant_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/table_service/data/table_gift.dart';

import '../../support/test_visits.dart';
import '../../support/vendor_test_app.dart';

void main() {
  testWidgets('the waiter gives the free dish without touching the bill', (tester) async {
    final app = VendorTestApp(signedIn: true);
    app.tables.visits = [
      testVisit(
        6,
        gifts: const [TableGift(id: 'g-1', dishName: 'Riz au gras', customerName: 'Awa')],
      ),
    ];
    await app.open(tester);
    await app.tap(tester, find.text('Salle'));
    await app.tap(tester, find.text('Table 6'));
    expect(find.text('Cadeaux de fidélité'), findsOneWidget);

    await app.tap(tester, find.text('Offrir'));
    expect(find.text('Offrir Riz au gras ?'), findsOneWidget);
    await app.tap(tester, find.text('Offrir').last);

    expect(app.tables.actions, contains('give g-1'));
    await tester.pump(const Duration(seconds: 10));
  });
}
