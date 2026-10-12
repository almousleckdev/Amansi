import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/referrals/data/attach_result_dto.dart';
import 'package:user_app/features/referrals/data/referral_status.dart';
import 'package:user_app/features/referrals/presentation/providers/invitation_scanner_builder_provider.dart';
import 'package:user_app/features/referrals/presentation/screens/scan_invitation_screen.dart';
import 'package:user_app/features/referrals/presentation/widgets/attach_result_content.dart';
import 'package:user_app/features/referrals/presentation/widgets/enter_code_sheet.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_referral_repository.dart';

void main() {
  late FakeReferralRepository repository;
  late void Function(String) scan;
  var cameraAvailable = true;

  setUp(() {
    repository = FakeReferralRepository();
    cameraAvailable = true;
    scan = (_) {};
  });

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referralRepositoryProvider.overrideWithValue(repository),
          invitationScannerBuilderProvider.overrideWithValue((context, onCode, onUnavailable) {
            scan = onCode;
            return cameraAvailable
                ? const SizedBox.expand(key: Key('fake_scanner'))
                : onUnavailable('The camera is off');
          }),
        ],
        child: MaterialApp(
          theme: ThemeData(platform: platform),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanInvitationScreen())),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(ScanInvitationScreen)));
  }

  testWidgets('shows the scanner with a hint and a way to type the code instead', (tester) async {
    final l10n = await pump(tester);

    expect(find.byKey(const Key('fake_scanner')), findsOneWidget);
    expect(find.text(l10n.scanHint), findsOneWidget);
    expect(find.byKey(ScanInvitationScreen.manualKey), findsOneWidget);
  });

  testWidgets('scanning a shared link sends only the token to the backend and confirms the join', (tester) async {
    final l10n = await pump(tester);

    scan('https://naddinaexpress.com/r/$sampleToken');
    await tester.pumpAndSettle();

    expect(repository.attachedTokens, [sampleToken]);
    expect(find.byType(AttachResultContent), findsOneWidget);
    expect(find.text(l10n.attachSuccessTitle), findsOneWidget);
    expect(find.text(l10n.attachSuccessFrom('Awa')), findsOneWidget);
    expect(
      find.text(l10n.attachSuccessReward('500 FCFA off, on orders of 2,000 FCFA or more, valid for 14 days')),
      findsOneWidget,
    );
  });

  testWidgets('finishing the confirmation closes the scanner', (tester) async {
    await pump(tester);
    scan(sampleToken);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AttachResultContent.doneKey));
    await tester.pumpAndSettle();

    expect(find.byType(ScanInvitationScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('says so when there is no reward configured yet', (tester) async {
    repository.attachResult = const AttachResultDto(
      referralId: 'ref-9',
      status: ReferralStatus.pending,
      inviterFirstName: 'Awa',
    );
    final l10n = await pump(tester);

    scan(sampleToken);
    await tester.pumpAndSettle();

    expect(find.text(l10n.attachSuccessNoReward), findsOneWidget);
  });

  testWidgets('something that is not an invitation is refused without calling the backend', (tester) async {
    final l10n = await pump(tester);

    scan('https://example.com/menu');
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(repository.attachedTokens, isEmpty);
    expect(find.text(l10n.attachInvalidCode), findsOneWidget);
    expect(find.byType(AttachResultContent), findsNothing);
  });

  testWidgets('a backend refusal is explained and the customer can scan again', (tester) async {
    repository.attachFailure = referralRefusal('REFERRAL_OWN_INVITATION');
    final l10n = await pump(tester);

    scan(sampleToken);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(l10n.errorReferralOwnInvitation), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));

    repository.attachFailure = null;
    scan(sampleToken);
    await tester.pumpAndSettle();

    expect(repository.attachedTokens, [sampleToken, sampleToken]);
    expect(find.byType(AttachResultContent), findsOneWidget);
  });

  testWidgets('each refusal has its own explanation', (tester) async {
    final cases = {
      'REFERRAL_INVALID_CODE': (AppLocalizations l10n) => l10n.errorReferralInvalidCode,
      'REFERRAL_EXPIRED': (AppLocalizations l10n) => l10n.errorReferralExpired,
      'REFERRAL_REVOKED': (AppLocalizations l10n) => l10n.errorReferralRevoked,
      'REFERRAL_FULL': (AppLocalizations l10n) => l10n.errorReferralFull,
      'REFERRAL_ALREADY_REFERRED': (AppLocalizations l10n) => l10n.errorReferralAlreadyReferred,
      'REFERRAL_NOT_NEW_CUSTOMER': (AppLocalizations l10n) => l10n.errorReferralNotNewCustomer,
    };

    for (final entry in cases.entries) {
      repository.attachFailure = referralRefusal(entry.key);
      final l10n = await pump(tester);

      scan(sampleToken);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(entry.value(l10n)), findsOneWidget, reason: entry.key);
      await tester.pumpAndSettle(const Duration(seconds: 6));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('seeing the same code many times in a row joins only once', (tester) async {
    await pump(tester);

    scan(sampleToken);
    scan(sampleToken);
    scan(sampleToken);
    await tester.pumpAndSettle();

    expect(repository.attachedTokens, [sampleToken]);
  });

  testWidgets('the code can be typed or pasted instead', (tester) async {
    final l10n = await pump(tester);

    await tester.tap(find.byKey(ScanInvitationScreen.manualKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(EnterCodeSheet.inputKey), 'https://naddinaexpress.com/r/$sampleToken');
    await tester.pump();
    await tester.tap(find.byKey(EnterCodeSheet.submitKey));
    await tester.pumpAndSettle();

    expect(repository.attachedTokens, [sampleToken]);
    expect(find.text(l10n.attachSuccessTitle), findsOneWidget);
  });

  testWidgets('a wrong code is explained inside the sheet so it can be corrected', (tester) async {
    repository.attachFailure = referralRefusal('REFERRAL_EXPIRED');
    final l10n = await pump(tester);

    await tester.tap(find.byKey(ScanInvitationScreen.manualKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(EnterCodeSheet.inputKey), sampleToken);
    await tester.pump();
    await tester.tap(find.byKey(EnterCodeSheet.submitKey));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorReferralExpired), findsOneWidget);
    expect(find.byType(EnterCodeSheet), findsOneWidget);
  });

  testWidgets('the join button waits for something to be typed', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(ScanInvitationScreen.manualKey));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<ElevatedButton>(
            find.descendant(of: find.byKey(EnterCodeSheet.submitKey), matching: find.byType(ElevatedButton)),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('without a camera the customer is told and can enter the code', (tester) async {
    cameraAvailable = false;
    await pump(tester);

    expect(find.text('The camera is off'), findsOneWidget);
    await tester.tap(find.byKey(ScanInvitationScreen.manualKey));
    await tester.pumpAndSettle();

    expect(find.byType(EnterCodeSheet), findsOneWidget);
  });

  testWidgets('speaks French', (tester) async {
    await pump(tester, locale: const Locale('fr'));

    expect(find.text('Scanner une invitation'), findsOneWidget);
    expect(find.text("Pointez la caméra vers le QR code Naddina d'un ami"), findsOneWidget);
  });

  testWidgets('works with the iPhone style too', (tester) async {
    await pump(tester, platform: TargetPlatform.iOS);
    scan(sampleToken);
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoAlertDialog), findsNothing);
    expect(find.byType(AttachResultContent), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
