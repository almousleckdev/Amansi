import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/reviews/data/review_filter.dart';
import 'package:user_app/features/reviews/data/rating_summary_dto.dart';
import 'package:user_app/features/reviews/data/review_dto.dart';
import 'package:user_app/features/reviews/data/review_report_reason.dart';
import 'package:user_app/features/reviews/data/review_reply_dto.dart';
import 'package:user_app/features/reviews/presentation/widgets/reviews_view.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  FakeReviewRepository repository, {
  TargetPlatform platform = TargetPlatform.android,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [reviewRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: ReviewsView(locationId: 'loc-1')),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the average, the count and the distribution', (tester) async {
    await _pump(tester, FakeReviewRepository());

    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('2 avis'), findsOneWidget);
    expect(find.byType(AmansiDistributionBar), findsNWidgets(5));
  });

  testWidgets('shows each review with its author, comment and age', (tester) async {
    await _pump(tester, FakeReviewRepository());

    expect(find.text('Awa T.'), findsOneWidget);
    expect(find.text('Très bon repas.'), findsOneWidget);
    expect(find.text('Moussa K.'), findsOneWidget);
    expect(find.text('Il y a 2 jours'), findsNWidgets(2));
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('a review without a comment still shows its author and stars', (tester) async {
    final repository = FakeReviewRepository()..reviews = buildReviews(items: [buildReview(comment: null)]);
    await _pump(tester, repository);

    expect(find.text('Awa T.'), findsOneWidget);
    expect(find.byType(AmansiStarRating), findsWidgets);
  });

  testWidgets('starts on All and asks the backend for each filter the customer picks', (tester) async {
    final repository = FakeReviewRepository();
    await _pump(tester, repository);

    expect(repository.requestedFilters, [ReviewFilter.all]);

    await tester.tap(find.text('Positifs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Négatifs'));
    await tester.pumpAndSettle();

    expect(repository.requestedFilters, [ReviewFilter.all, ReviewFilter.positive, ReviewFilter.negative]);
    expect(
      tester.widget<ActionChip>(find.widgetWithText(ActionChip, 'Négatifs')).backgroundColor,
      AmansiColors.primary,
    );
  });

  testWidgets('says so when there are no reviews, without inventing any', (tester) async {
    final repository = FakeReviewRepository()
      ..reviews = buildReviews(items: const [], summary: const RatingSummaryDto(average: 0, count: 0));
    await _pump(tester, repository);

    expect(find.text('Aucun avis pour le moment.'), findsOneWidget);
    expect(find.text('Aucun avis'), findsOneWidget);
  });

  testWidgets('offers a retry when the reviews fail to load', (tester) async {
    final repository = FakeReviewRepository()..error = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, repository);

    expect(find.byType(ErrorRetryView), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Awa T.'), findsOneWidget);
  });

  testWidgets('uses Cupertino stars and chips on iOS and Material ones on Android', (tester) async {
    await _pump(tester, FakeReviewRepository(), platform: TargetPlatform.iOS);
    expect(find.byIcon(Icons.star), findsWidgets);
    expect(find.byType(ActionChip), findsNothing);
    expect(find.byType(CupertinoButton), findsWidgets);
  });

  testWidgets('uses Material stars and chips on Android', (tester) async {
    await _pump(tester, FakeReviewRepository());
    expect(find.byIcon(Icons.star), findsWidgets);
    expect(find.byType(ActionChip), findsNWidgets(4));
    expect(find.byType(CupertinoButton), findsNothing);
  });

  testWidgets('shows the restaurant reply under the review it answers', (tester) async {
    final repository = FakeReviewRepository()
      ..reviews = buildReviews(
        items: [buildReview(id: 'r-1', comment: 'Trop long')]
            .map(
              (review) => ReviewDto(
                id: review.id,
                reviewerName: review.reviewerName,
                rating: review.rating,
                comment: review.comment,
                createdAt: review.createdAt,
                reply: ReviewReplyDto(body: 'Désolé, nous renforçons l\'équipe.', repliedAt: DateTime.now()),
              ),
            )
            .toList(),
      );
    await _pump(tester, repository);

    expect(find.text('Réponse du restaurant'), findsOneWidget);
    expect(find.text('Désolé, nous renforçons l\'équipe.'), findsOneWidget);
  });

  testWidgets('a review without a reply shows no reply block', (tester) async {
    await _pump(tester, FakeReviewRepository());

    expect(find.text('Réponse du restaurant'), findsNothing);
  });

  testWidgets('reporting a review asks for a reason and sends it', (tester) async {
    final repository = FakeReviewRepository();
    await _pump(tester, repository, platform: TargetPlatform.iOS);

    await tester.tap(find.text('Signaler').first);
    await tester.pumpAndSettle();
    expect(find.text('Pourquoi signalez-vous cet avis ?'), findsOneWidget);
    await tester.tap(find.text('Offensant ou abusif'));
    await tester.pumpAndSettle();

    expect(repository.reports, [('r-1', ReviewReportReason.offensive)]);
    expect(find.text('Merci. Nous allons examiner cet avis.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('closing the reason sheet reports nothing', (tester) async {
    final repository = FakeReviewRepository();
    await _pump(tester, repository, platform: TargetPlatform.iOS);

    await tester.tap(find.text('Signaler').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(repository.reports, isEmpty);
  });

  testWidgets('tells the customer when the report is refused, for example already sent', (tester) async {
    final repository = FakeReviewRepository()
      ..reportError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'ALREADY_REPORTED');
    await _pump(tester, repository);

    await tester.tap(find.text('Signaler').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam ou publicité'));
    await tester.pumpAndSettle();

    expect(repository.reports, isEmpty);
    expect(find.text('Merci. Nous allons examiner cet avis.'), findsNothing);
  });
}
