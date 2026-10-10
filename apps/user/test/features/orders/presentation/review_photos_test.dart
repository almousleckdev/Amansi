import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/presentation/providers/review_photo_picker_provider.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/features/orders/presentation/widgets/review_photo_row.dart';

import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';

void main() {
  late List<String> offered;

  Future<OrdersHarness> openReview(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness();
    harness.orders.orders = [buildTrackedOrder(status: OrderStatus.delivered)];
    var next = 0;
    PickReviewPhoto picker() =>
        () async => next < offered.length ? offered[next++] : null;
    await tester.pumpWidget(
      harness.app(
        const OrdersScreen(),
        overrides: [isSignedInProvider.overrideWithValue(true), reviewPhotoPickerProvider.overrideWithValue(picker())],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('À évaluer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laisser un avis'));
    await tester.pumpAndSettle();
    return harness;
  }

  Future<void> addPhoto(WidgetTester tester) async {
    await tester.tap(find.text('Ajouter une photo'));
    await tester.pumpAndSettle();
  }

  Future<void> removePhoto(WidgetTester tester, String label) async {
    await tester.drag(find.text(label), const Offset(-300, 0));
    await tester.pumpAndSettle();
    final row = find.ancestor(of: find.text(label), matching: find.byType(ReviewPhotoRow));
    await tester.tap(find.descendant(of: row, matching: find.text('Retirer')));
    await tester.pumpAndSettle();
  }

  setUp(() => offered = ['/tmp/a.jpg', '/tmp/b.jpg', '/tmp/c.jpg', '/tmp/d.jpg', '/tmp/e.jpg']);

  testWidgets('the review form offers to add a photo and explains the limit and the swipe', (tester) async {
    await openReview(tester);

    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Ajouter une photo'), findsOneWidget);
    expect(find.textContaining('4 photos maximum'), findsOneWidget);
    expect(find.byType(ReviewPhotoRow), findsNothing);
  });

  testWidgets('each added photo gets its own row', (tester) async {
    await openReview(tester);

    await addPhoto(tester);
    await addPhoto(tester);

    expect(find.byType(ReviewPhotoRow), findsNWidgets(2));
    expect(find.text('Photo 1'), findsOneWidget);
    expect(find.text('Photo 2'), findsOneWidget);
  });

  testWidgets('four photos is the limit, and the add button goes away', (tester) async {
    await openReview(tester);

    for (var count = 0; count < 4; count++) {
      await addPhoto(tester);
    }

    expect(find.byType(ReviewPhotoRow), findsNWidgets(4));
    expect(find.text('Ajouter une photo'), findsNothing);
  });

  testWidgets('swiping a photo to the left removes it and brings the add button back', (tester) async {
    await openReview(tester);
    for (var count = 0; count < 4; count++) {
      await addPhoto(tester);
    }

    await removePhoto(tester, 'Photo 2');

    expect(find.byType(ReviewPhotoRow), findsNWidgets(3));
    expect(find.text('Ajouter une photo'), findsOneWidget);
  });

  testWidgets('cancelling the picker adds nothing', (tester) async {
    offered = [];
    await openReview(tester);

    await addPhoto(tester);

    expect(find.byType(ReviewPhotoRow), findsNothing);
  });

  testWidgets('the photos that are left when the review is sent go with it, in order', (tester) async {
    final harness = await openReview(tester);
    for (var count = 0; count < 3; count++) {
      await addPhoto(tester);
    }
    await removePhoto(tester, 'Photo 1');
    await tester.tap(find.byIcon(Icons.star_border).at(4));
    await tester.pump();

    await tester.tap(find.text('Envoyer mon avis'));
    await tester.pumpAndSettle();

    expect(harness.reviews.submitted.single.photoPaths, ['/tmp/b.jpg', '/tmp/c.jpg']);
  });

  testWidgets('the same photo cannot be added twice', (tester) async {
    offered = ['/tmp/a.jpg', '/tmp/a.jpg'];
    await openReview(tester);

    await addPhoto(tester);
    await addPhoto(tester);

    expect(find.byType(ReviewPhotoRow), findsOneWidget);
    expect(find.byType(AmansiButton), findsWidgets);
  });
}
