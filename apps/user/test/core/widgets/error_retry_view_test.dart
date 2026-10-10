import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/session/session_restarter_provider.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/network/auth_token_store.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

class _FakeAuthTokenStore extends AuthTokenStore {
  bool cleared = false;

  @override
  Future<void> clear() async {
    cleared = true;
  }

  @override
  Future<String?> readAccessToken() async => 'token';

  @override
  Future<String?> readRefreshToken() async => 'refresh';

  @override
  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {}
}

Widget _harness(Object error, VoidCallback onRetry, {AuthTokenStore? tokenStore}) {
  return ProviderScope(
    overrides: [if (tokenStore != null) authTokenStoreProvider.overrideWithValue(tokenStore)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ErrorRetryView(error: error, onRetry: onRetry),
      ),
    ),
  );
}

void main() {
  testWidgets('shows a retry button that invokes onRetry for a generic error', (tester) async {
    var retried = false;
    await tester.pumpWidget(_harness(Exception('boom'), () => retried = true));

    final l10n = AppLocalizations.of(tester.element(find.byType(ErrorRetryView)));
    expect(find.text(l10n.errorGeneric), findsOneWidget);

    await tester.tap(find.widgetWithText(AmansiButton, l10n.tryAgainAction));
    expect(retried, isTrue);
  });

  testWidgets('shows a localized message for an ApiException', (tester) async {
    await tester.pumpWidget(_harness(const ApiException(kind: ApiErrorKind.network), () {}));

    final l10n = AppLocalizations.of(tester.element(find.byType(ErrorRetryView)));
    expect(find.text(l10n.networkError), findsOneWidget);
  });

  testWidgets('offers log-in-again instead of retry when the session expired', (tester) async {
    final restartsBefore = appSessionRestarter.generation;
    final tokenStore = _FakeAuthTokenStore();
    await tester.pumpWidget(
      _harness(const ApiException(kind: ApiErrorKind.sessionExpired), () {}, tokenStore: tokenStore),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(ErrorRetryView)));
    expect(find.text(l10n.tryAgainAction), findsNothing);
    expect(find.text(l10n.logInAgainAction), findsOneWidget);

    await tester.tap(find.text(l10n.logInAgainAction));
    await tester.pumpAndSettle();

    expect(tokenStore.cleared, isTrue);
    expect(appSessionRestarter.generation, restartsBefore + 1);
  });
}
