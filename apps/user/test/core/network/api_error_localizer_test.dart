import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_localizer.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  const ApiErrorStrings shared = FrenchApiErrorStrings();
  final expected = <ApiErrorKind, String Function(AppLocalizations)>{
    ApiErrorKind.validation: (l10n) => 'why',
    ApiErrorKind.invalidCredentials: (l10n) => 'why',
    ApiErrorKind.rateLimited: (l10n) => shared.rateLimited,
    ApiErrorKind.expired: (l10n) => shared.codeExpired,
    ApiErrorKind.domainRuleViolated: (l10n) => 'why',
    ApiErrorKind.conflict: (l10n) => 'why',
    ApiErrorKind.passwordNotSet: (l10n) => 'why',
    ApiErrorKind.accountNotFound: (l10n) => l10n.errorGeneric,
    ApiErrorKind.network: (l10n) => shared.network,
    ApiErrorKind.unknown: (l10n) => l10n.errorGeneric,
    ApiErrorKind.forbidden: (l10n) => l10n.errorGeneric,
    ApiErrorKind.accountBlocked: (l10n) => l10n.accountBlocked,
    ApiErrorKind.accountDeleted: (l10n) => l10n.accountDeleted,
    ApiErrorKind.accountRemoved: (l10n) => l10n.errorGeneric,
    ApiErrorKind.sessionExpired: (l10n) => shared.sessionExpired,
  };

  Future<BuildContext> openContext(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('fr'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pump();
    return context;
  }

  testWidgets('every kind of failure has its own message', (tester) async {
    final context = await openContext(tester);
    final l10n = AppLocalizations.of(context);

    expect(expected.keys.toSet(), ApiErrorKind.values.toSet());
    for (final MapEntry(key: kind, value: message) in expected.entries) {
      expect(
        localizeApiError(context, ApiException(kind: kind, detail: 'why')),
        message(l10n),
        reason: '$kind',
      );
    }
  });

  testWidgets('a conflict and a broken rule explain the same code the same way', (tester) async {
    final context = await openContext(tester);
    final l10n = AppLocalizations.of(context);

    for (final kind in [ApiErrorKind.conflict, ApiErrorKind.domainRuleViolated]) {
      expect(
        localizeApiError(context, ApiException(kind: kind, code: 'WISHLIST_FULL', detail: 'why')),
        l10n.errorWishlistFull,
      );
    }
  });
}
