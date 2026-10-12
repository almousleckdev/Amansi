import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/referrals/application/invitation_time_left.dart';
import 'package:user_app/features/referrals/application/invitation_token_parser.dart';
import 'package:user_app/features/referrals/application/reward_description.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_referral_repository.dart';

void main() {
  group('InvitationTokenParser', () {
    test('accepts the bare token', () {
      expect(InvitationTokenParser.parse(sampleToken), sampleToken);
    });

    test('takes the token out of the shared link', () {
      expect(InvitationTokenParser.parse('https://naddinaexpress.com/r/$sampleToken'), sampleToken);
      expect(InvitationTokenParser.parse('https://naddinaexpress.com/r/$sampleToken/'), sampleToken);
      expect(InvitationTokenParser.parse('https://anything.test/some/path/$sampleToken?utm=1'), sampleToken);
    });

    test('takes the token from a token query parameter', () {
      expect(InvitationTokenParser.parse('https://naddinaexpress.com/join?token=$sampleToken'), sampleToken);
    });

    test('ignores surrounding whitespace from pasting', () {
      expect(InvitationTokenParser.parse('  $sampleToken\n'), sampleToken);
    });

    test('refuses anything that is not an invitation without trusting it', () {
      for (final bad in [
        null,
        '',
        '   ',
        'hello',
        'short-token',
        'a' * 121,
        'https://naddinaexpress.com/',
        'https://naddinaexpress.com/r/short',
        'https://naddinaexpress.com/r/token with spaces ${'a' * 30}',
        'javascript:alert(1)',
        '${'a' * 50}!!!',
        '1234567890' * 80,
      ]) {
        expect(InvitationTokenParser.parse(bad), isNull, reason: '$bad');
      }
    });

    test('a customer identifier is not mistaken for a token', () {
      expect(InvitationTokenParser.parse('3f2b8c1e-5d4a-4b6e-9c7f-1a2b3c4d5e6f'), isNull);
    });
  });

  group('wording of a reward', () {
    Future<AppLocalizations> l10n(WidgetTester tester, String locale) async {
      late AppLocalizations found;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              found = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return found;
    }

    testWidgets('a fixed reward with a minimum order and a validity', (tester) async {
      final text = RewardDescription.of(
        await l10n(tester, 'en'),
        'en',
        percentage: false,
        value: 1000,
        minimumOrder: 3000,
        validDays: 30,
      );

      expect(text, '1,000 FCFA off, on orders of 3,000 FCFA or more, valid for 30 days');
    });

    testWidgets('a percentage reward with a cap', (tester) async {
      final text = RewardDescription.of(
        await l10n(tester, 'en'),
        'en',
        percentage: true,
        value: 1500,
        maxDiscount: 2000,
      );

      expect(text, '15% off, up to 2,000 FCFA');
    });

    testWidgets('a fractional percentage keeps its decimals', (tester) async {
      final text = RewardDescription.of(await l10n(tester, 'en'), 'en', percentage: true, value: 1250);

      expect(text, '12.5% off');
    });

    testWidgets('a bare reward has no extras', (tester) async {
      expect(RewardDescription.of(await l10n(tester, 'en'), 'en', percentage: false, value: 500), '500 FCFA off');
    });

    testWidgets('is written in French too', (tester) async {
      final text = RewardDescription.of(
        await l10n(tester, 'fr'),
        'fr',
        percentage: false,
        value: 1000,
        minimumOrder: 3000,
        validDays: 14,
      );

      expect(text, contains('de réduction'));
      expect(text, contains('dès'));
      expect(text, contains('valable 14 jours'));
    });
  });

  group('time left', () {
    Future<AppLocalizations> english(WidgetTester tester) async {
      late AppLocalizations found;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              found = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return found;
    }

    testWidgets('shows days and hours, then hours and minutes, then minutes', (tester) async {
      final l10n = await english(tester);

      expect(InvitationTimeLeft.of(l10n, const Duration(days: 14, hours: 3, minutes: 5)), '14d 3h');
      expect(InvitationTimeLeft.of(l10n, const Duration(hours: 5, minutes: 12)), '5h 12m');
      expect(InvitationTimeLeft.of(l10n, const Duration(minutes: 9, seconds: 30)), '9 min');
      expect(InvitationTimeLeft.of(l10n, const Duration(seconds: 20)), '1 min');
    });

    testWidgets('says expired when nothing is left', (tester) async {
      final l10n = await english(tester);

      expect(InvitationTimeLeft.of(l10n, Duration.zero), 'Expired');
      expect(InvitationTimeLeft.of(l10n, const Duration(minutes: -5)), 'Expired');
    });
  });
}
