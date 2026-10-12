import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/feedback/presentation/screens/feedback_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_feedback_repository.dart';

Future<void> _pump(WidgetTester tester, FakeFeedbackRepository repository) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [feedbackRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FeedbackScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _sendEnabled(WidgetTester tester) =>
    tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Envoyer')).onPressed != null;

void main() {
  testWidgets('a problem cannot be sent empty and is sent with its text', (tester) async {
    final repository = FakeFeedbackRepository();
    await _pump(tester, repository);
    expect(_sendEnabled(tester), isFalse);

    await tester.enterText(find.byType(EditableText), '  Le panier se vide  ');
    await tester.pump();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(repository.sent, ['ISSUE::Le panier se vide']);
  });

  testWidgets('an improvement is sent as an improvement', (tester) async {
    final repository = FakeFeedbackRepository();
    await _pump(tester, repository);

    await tester.tap(find.text('Suggérer une amélioration'));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'Payer par Orange Money');
    await tester.pump();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(repository.sent, ['IMPROVEMENT::Payer par Orange Money']);
  });

  testWidgets('rating Naddina needs a star rating and the comment is optional', (tester) async {
    final repository = FakeFeedbackRepository();
    await _pump(tester, repository);

    await tester.tap(find.text('Noter Naddina'));
    await tester.pump();
    expect(_sendEnabled(tester), isFalse);
    await tester.tap(find.byKey(const Key('rating-5')));
    await tester.pump();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(repository.sent, ['REVIEW:5:']);
    expect(find.text('Merci. Votre message est arrivé à l\'équipe Naddina.'), findsNothing);
  });

  testWidgets('keeps the form open and tells the customer when sending fails', (tester) async {
    final repository = FakeFeedbackRepository()..error = const ApiException(kind: ApiErrorKind.domainRuleViolated);
    await _pump(tester, repository);

    await tester.enterText(find.byType(EditableText), 'Bug');
    await tester.pump();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(repository.sent, isEmpty);
    expect(find.byType(FeedbackScreen), findsOneWidget);
  });

  testWidgets('the three kinds are shown with the same tabs as the rest of the app', (tester) async {
    await _pump(tester, FakeFeedbackRepository());

    expect(find.byType(AmansiTabBar), findsOneWidget);
    expect(find.text('Signaler un problème'), findsOneWidget);
    expect(find.text('Suggérer une amélioration'), findsOneWidget);
    expect(find.text('Noter Naddina'), findsOneWidget);
  });
}
