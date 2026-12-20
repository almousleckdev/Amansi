import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/features/feedback/presentation/screens/feedback_screen.dart';
import 'package:user_app/features/support/presentation/screens/customer_support_screen.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../core/platform/support/fake_external_actions.dart';
import '../../support/chat_test_overrides.dart';
import '../../support/push_test_overrides.dart';

void main() {
  Future<AppLocalizations> pump(WidgetTester tester, FakeExternalActions external) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...chatTestOverrides(),
          ...pushTestOverrides(),
          isSignedInProvider.overrideWithValue(true),
          externalActionsProvider.overrideWithValue(external),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CustomerSupportScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(CustomerSupportScreen)));
  }

  testWidgets('calls the Naddina support number', (tester) async {
    final external = FakeExternalActions();
    final l10n = await pump(tester, external);

    await tester.tap(find.text(l10n.callSupportAction));
    await tester.pump();

    expect(external.calls, ['+22369654108']);
  });

  testWidgets('opens WhatsApp on the support number', (tester) async {
    final external = FakeExternalActions();
    final l10n = await pump(tester, external);

    await tester.tap(find.text(l10n.whatsappSupportAction));
    await tester.pump();

    expect(external.openedLinks.single.toString(), 'https://wa.me/22369654108');
  });

  testWidgets('opens an email to the support address', (tester) async {
    final external = FakeExternalActions();
    final l10n = await pump(tester, external);

    await tester.tap(find.text(l10n.emailSupportAction));
    await tester.pump();

    expect(external.openedLinks.single.toString(), 'mailto:support@naddinaexpress.com');
  });

  testWidgets('the help centre opens the website help page', (tester) async {
    final external = FakeExternalActions();
    final l10n = await pump(tester, external);

    await tester.tap(find.text(l10n.supportHelpCenterRow));
    await tester.pump();

    expect(external.openedLinks.single.toString(), 'https://naddinaexpress.com/en/help');
  });

  testWidgets('Help and feedback opens the feedback screen', (tester) async {
    final l10n = await pump(tester, FakeExternalActions());

    await tester.tap(find.text(l10n.helpFeedbackTitle));
    await tester.pumpAndSettle();

    expect(find.byType(FeedbackScreen), findsOneWidget);
  });
}
