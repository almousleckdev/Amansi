import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/booking/presentation/booking_error_message.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

Future<String> _message(WidgetTester tester, ApiException error, {String locale = 'en'}) async {
  late String result;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          result = describeBookingError(context, error);
          return const SizedBox();
        },
      ),
    ),
  );
  return result;
}

ApiException _error(String code, {ApiErrorKind kind = ApiErrorKind.domainRuleViolated}) =>
    ApiException(kind: kind, code: code, detail: 'English backend text');

void main() {
  testWidgets('explains a full time slot', (tester) async {
    expect(await _message(tester, _error('BOOKING_SLOT_FULL')), 'That time is full. Please choose another time.');
  });

  testWidgets('speaks French when the app does', (tester) async {
    expect(
      await _message(tester, _error('BOOKING_SLOT_FULL'), locale: 'fr'),
      'Cette heure est complète. Choisissez une autre heure.',
    );
  });

  testWidgets('has a message for every refusal the backend can give', (tester) async {
    const codes = [
      'BOOKING_SLOT_FULL',
      'BOOKING_CLOSED',
      'BOOKING_TOO_SOON',
      'BOOKING_TOO_FAR',
      'BOOKING_PARTY_SIZE',
      'BOOKING_NOT_ACCEPTING',
      'BOOKING_UNKNOWN_DISH',
      'BOOKING_INVALID_OPTIONS',
      'BOOKING_ALREADY_BOOKED',
      'BOOKING_PASSED',
    ];
    for (final code in codes) {
      final message = await _message(tester, _error(code));
      expect(message, isNot('English backend text'), reason: code);
      expect(message, isNotEmpty, reason: code);
    }
  });

  testWidgets('never shows the raw backend sentence for a booking refusal', (tester) async {
    expect(await _message(tester, _error('BOOKING_CLOSED')), isNot(contains('English')));
  });

  testWidgets('falls back to the standard message for anything else', (tester) async {
    final message = await _message(tester, const ApiException(kind: ApiErrorKind.network));

    expect(message, "Couldn't connect. Check your internet connection.");
  });
}
