import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_error_localizer.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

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
    ApiErrorKind.forbidden: (l10n) => l10n.errorForbidden,
    ApiErrorKind.accountBlocked: (l10n) => l10n.errorForbidden,
    ApiErrorKind.accountDeleted: (l10n) => l10n.errorForbidden,
    ApiErrorKind.accountRemoved: (l10n) => l10n.accountRemoved,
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

  testWidgets('a known code is explained whatever the kind', (tester) async {
    final context = await openContext(tester);

    expect(
      localizeApiError(context, const ApiException(kind: ApiErrorKind.conflict, code: 'NOT_AT_PICKUP', detail: 'why')),
      AppLocalizations.of(context).errorNotAtPickup,
    );
  });
}
