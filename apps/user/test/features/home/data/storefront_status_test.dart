import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/data/storefront_status.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

Future<AppLocalizations> _l10n(WidgetTester tester) async {
  late AppLocalizations result;
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          result = AppLocalizations.of(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return result;
}

void main() {
  testWidgets('describes an open location', (tester) async {
    final l10n = await _l10n(tester);

    expect(describeAvailability(l10n, availability: 'OPEN', nextOpensAt: null), l10n.openStatusLabel);
  });

  testWidgets('describes a closed location with no reopen time', (tester) async {
    final l10n = await _l10n(tester);

    expect(describeAvailability(l10n, availability: 'CLOSED', nextOpensAt: null), l10n.closedStatusLabel);
  });

  testWidgets('describes a closed location with a formatted reopen time', (tester) async {
    final l10n = await _l10n(tester);

    final text = describeAvailability(
      l10n,
      availability: 'CLOSED',
      nextOpensAt: DateTime(2026, 9, 28, 8, 0),
    );

    expect(text, l10n.closedOpensAtLabel('08:00'));
  });

  testWidgets('maps every known cannotOrderReason code to a localized message', (tester) async {
    final l10n = await _l10n(tester);

    expect(describeCannotOrderReason(l10n, 'BUSINESS_NOT_ACTIVE'), l10n.reasonBusinessNotActiveMessage);
    expect(describeCannotOrderReason(l10n, 'LOCATION_CLOSED'), l10n.reasonLocationClosedMessage);
    expect(
      describeCannotOrderReason(l10n, 'LOCATION_TEMPORARILY_UNAVAILABLE'),
      l10n.reasonLocationTemporarilyUnavailableMessage,
    );
    expect(describeCannotOrderReason(l10n, 'OUTSIDE_OPENING_HOURS'), l10n.reasonOutsideOpeningHoursMessage);
    expect(describeCannotOrderReason(l10n, 'OUTSIDE_DELIVERY_AREA'), l10n.reasonOutsideDeliveryAreaMessage);
  });

  testWidgets('names the minimum order only when the server gave its amount', (tester) async {
    final l10n = await _l10n(tester);

    expect(describeCannotOrderReason(l10n, 'BELOW_MINIMUM_ORDER', minimumOrder: '5 000 FCFA'),
        l10n.reasonBelowMinimumOrderMessage('5 000 FCFA'));
    expect(describeCannotOrderReason(l10n, 'BELOW_MINIMUM_ORDER'), isNull);
  });

  testWidgets('returns null for a null or unrecognized reason code', (tester) async {
    final l10n = await _l10n(tester);

    expect(describeCannotOrderReason(l10n, null), isNull);
    expect(describeCannotOrderReason(l10n, 'SOMETHING_NEW'), isNull);
  });
}
