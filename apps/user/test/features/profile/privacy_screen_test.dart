import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows the pending privacy policy message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PrivacyScreen(),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(PrivacyScreen)));
    expect(find.text(l10n.privacyPolicyPendingMessage), findsOneWidget);
  });
}
