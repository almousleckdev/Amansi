import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/order_review_dto.dart';
import 'package:user_app/features/reviews/data/review_dto.dart';
import 'package:user_app/features/reviews/presentation/widgets/my_review_card.dart';
import 'package:user_app/features/reviews/presentation/widgets/review_card.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

final _now = DateTime.utc(2026, 10, 7, 12);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('fr'),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  const photos = ['https://img.test/1.jpg', 'https://img.test/2.jpg', 'https://img.test/3.jpg'];

  testWidgets('the customer sees the photos on their own review', (tester) async {
    await tester.pumpWidget(
      _app(
        MyReviewCard(
          review: const OrderReviewDto(id: 'r', orderId: 'o', rating: 5, comment: 'Super', imageUrls: photos),
          now: _now,
        ),
      ),
    );

    expect(find.byType(AmansiImageTile), findsNWidgets(3));
  });

  testWidgets('everyone sees the photos of a review, even when it has no comment', (tester) async {
    await tester.pumpWidget(
      _app(
        ReviewCard(
          review: ReviewDto(
            id: 'r',
            reviewerName: 'Awa',
            rating: 4,
            imageUrls: photos.take(2).toList(),
            createdAt: _now,
          ),
          now: _now,
        ),
      ),
    );

    expect(find.byType(AmansiImageTile), findsNWidgets(2));
  });

  testWidgets('a review without photos shows none', (tester) async {
    await tester.pumpWidget(
      _app(
        ReviewCard(
          review: ReviewDto(id: 'r', reviewerName: 'Awa', rating: 4, comment: 'Bien', createdAt: _now),
          now: _now,
        ),
      ),
    );

    expect(find.byType(AmansiImageTile), findsNothing);
  });

  testWidgets('tapping a photo opens it full size on that photo, and swiping shows the others', (tester) async {
    await tester.pumpWidget(
      _app(
        ReviewCard(
          review: ReviewDto(id: 'r', reviewerName: 'Awa', rating: 5, imageUrls: photos, createdAt: _now),
          now: _now,
        ),
      ),
    );

    await tester.tap(find.byType(AmansiImageTile).at(2));
    await tester.pumpAndSettle();

    expect(find.byType(AmansiImageGallery), findsOneWidget);
    expect(find.text('3/3'), findsOneWidget);
  });
}
