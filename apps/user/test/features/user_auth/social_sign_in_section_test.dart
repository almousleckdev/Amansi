import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/auth_state.dart';
import 'package:user_app/features/user_auth/presentation/widgets/social_sign_in_section.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

Widget _host(TargetPlatform platform) {
  return MaterialApp(
    theme: ThemeData(platform: platform),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SocialSignInSection(state: const AuthState(), onSelected: (_) {}),
    ),
  );
}

void main() {
  testWidgets('Android offers Google sign-in and no Apple sign-in', (tester) async {
    await tester.pumpWidget(_host(TargetPlatform.android));

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsNothing);
  });

  testWidgets('iOS offers both Google and Apple sign-in', (tester) async {
    await tester.pumpWidget(_host(TargetPlatform.iOS));

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
  });

  testWidgets('macOS offers Apple sign-in too', (tester) async {
    await tester.pumpWidget(_host(TargetPlatform.macOS));

    expect(find.text('Continue with Apple'), findsOneWidget);
  });
}
