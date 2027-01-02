import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/review_test_app.dart';

void main() {
  final now = DateTime.utc(2026, 10, 7, 12);
  final review = ReviewDto(
    id: 'r',
    reviewerName: 'Awa T.',
    rating: 4,
    comment: 'Très bon',
    createdAt: now.subtract(const Duration(days: 2)),
  );
  final answered = review.withReply(ReviewReplyDto(body: 'Merci !', repliedAt: now));

  testWidgets('shows who wrote, when, and the reply of the restaurant', (tester) async {
    await tester.pumpWidget(reviewTestApp(ReviewCard(review: answered, now: now)));

    expect(find.text('A'), findsOneWidget);
    expect(find.text('Awa T.'), findsOneWidget);
    expect(find.text('Il y a 2 jours'), findsOneWidget);
    expect(find.text('Très bon'), findsOneWidget);
    expect(find.text('Réponse du restaurant'), findsOneWidget);
    expect(find.text('Merci !'), findsOneWidget);
  });

  testWidgets('an app can add the place, a notice, its own reply title and buttons', (tester) async {
    await tester.pumpWidget(
      reviewTestApp(
        ReviewCard(
          review: answered,
          now: now,
          place: 'ACI 2000',
          notice: const Text('Retiré'),
          replyTitle: 'Votre réponse',
          actions: const [Text('Modifier')],
        ),
      ),
    );

    for (final text in ['Livraison, ACI 2000', 'Retiré', 'Votre réponse', 'Modifier']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.text('Réponse du restaurant'), findsNothing);
  });

  testWidgets('a review after a visit says so and shows the marks that were given', (tester) async {
    final visit = ReviewDto.fromJson({
      'id': 'r',
      'reviewerName': 'Awa T.',
      'rating': 5,
      'kind': 'ON_SITE',
      'marks': {'food': 5, 'service': 3, 'atmosphere': null},
      'createdAt': now.toIso8601String(),
    });
    await tester.pumpWidget(
      reviewTestApp(
        ReviewCard(
          review: visit.withReply(ReviewReplyDto(body: 'Merci !', repliedAt: now)),
          now: now,
        ),
      ),
    );

    expect(find.text('Sur place'), findsOneWidget);
    expect(find.text('Plats'), findsOneWidget);
    expect(find.text('Service'), findsOneWidget);
    expect(find.text('Ambiance'), findsNothing);
  });

  testWidgets('a reviewer without a name still has an avatar', (tester) async {
    final nameless = ReviewDto(id: 'r', reviewerName: '', rating: 1, createdAt: now);
    await tester.pumpWidget(reviewTestApp(ReviewCard(review: nameless, now: now)));

    expect(find.byType(AmansiAvatar), findsOneWidget);
  });

  testWidgets('the reason of a report is chosen from the list', (tester) async {
    ReviewReportReason? chosen;
    await tester.pumpWidget(
      reviewTestApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => chosen = await chooseReviewReportReason(context),
            child: const Text('Signaler'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Signaler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pas un vrai client'));
    await tester.pumpAndSettle();

    expect(chosen, ReviewReportReason.fake);
  });

  testWidgets('the summary counts the reviews', (tester) async {
    await tester.pumpWidget(
      reviewTestApp(const ReviewSummaryCard(summary: RatingSummaryDto(average: 4.5, count: 2, distribution: {5: 1}))),
    );

    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('2 avis'), findsOneWidget);
  });

  testWidgets('buttons go to a second line when a small screen has no room', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      reviewTestApp(
        ReviewCard(review: review, now: now, actions: const [Text('Signaler'), Text('Modifier la réponse')]),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Modifier la réponse')).dy,
      greaterThan(tester.getTopLeft(find.text('Signaler')).dy),
    );
  });
}
