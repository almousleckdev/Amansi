import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/referrals/data/attach_result_dto.dart';
import 'package:user_app/features/referrals/data/referral_status.dart';
import 'package:user_app/features/referrals/presentation/widgets/attach_result_content.dart';
import 'package:user_app/features/referrals/presentation/widgets/enter_code_sheet.dart';
import 'package:user_app/features/scan/presentation/providers/code_scanner_builder_provider.dart';
import 'package:user_app/features/scan/presentation/providers/scan_sound_provider.dart';
import 'package:user_app/features/scan/presentation/screens/scan_code_screen.dart';
import 'package:user_app/features/scan/presentation/widgets/scan_frame.dart';
import 'package:user_app/features/scan/presentation/widgets/scan_overlay.dart';
import 'package:user_app/features/table_visit/data/table_dto.dart';
import 'package:user_app/features/table_visit/presentation/screens/table_menu_screen.dart';
import 'package:user_app/features/table_visit/presentation/widgets/table_welcome_dialog.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../booking/support/fakes.dart';
import '../home/support/fakes.dart';
import '../referrals/support/fake_referral_repository.dart';
import '../restaurant/support/fakes.dart';
import '../table_visit/support/fake_table_visit_repository.dart';
import 'support/fake_scan_sound.dart';

void main() {
  late FakeReferralRepository repository;
  late void Function(String) scan;
  late FakeStorefrontRepository storefront;
  late FakeScanSound sound;
  var frameIsGreen = false;
  var cameraAvailable = true;
  var signedIn = true;

  setUp(() {
    repository = FakeReferralRepository();
    storefront = FakeStorefrontRepository()..table = TableDto(number: 5, location: buildLocation());
    sound = FakeScanSound();
    frameIsGreen = false;
    cameraAvailable = true;
    signedIn = true;
    scan = (_) {};
  });

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    Locale locale = const Locale('en'),
    Size size = const Size(900, 2000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referralRepositoryProvider.overrideWithValue(repository),
          storefrontRepositoryProvider.overrideWithValue(storefront),
          tableVisitRepositoryProvider.overrideWithValue(FakeTableVisitRepository()),
          bookingRepositoryProvider.overrideWithValue(FakeBookingRepository()),
          isSignedInProvider.overrideWithValue(signedIn),
          scanSoundProvider.overrideWithValue(sound),
          codeScannerBuilderProvider.overrideWithValue(({required onCode, required onUnavailable, required hasRead}) {
            scan = onCode;
            frameIsGreen = hasRead;
            return cameraAvailable
                ? ScanOverlay(key: const Key('fake_scanner'), hasRead: hasRead, lightIsOn: true, onLight: () {})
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
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanCodeScreen())),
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
    return AppLocalizations.of(tester.element(find.byType(ScanCodeScreen)));
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('only the back arrow, the frame, the light and the hint are shown on ${platform.name}', (tester) async {
      final l10n = await pump(tester, platform: platform);

      expect(find.byKey(const Key('fake_scanner')), findsOneWidget);
      expect(find.text(l10n.scanHint), findsOneWidget);
      expect(find.byType(AmansiAppBar), findsNothing);
      expect(find.byKey(ScanCodeScreen.manualKey), findsNothing);
      await tester.tap(find.byType(AmansiBackButton));
      await tester.pumpAndSettle();
      expect(find.byType(ScanCodeScreen), findsNothing);
    });

    testWidgets('the frame is in the middle of the ${platform.name} screen and the light well below it', (
      tester,
    ) async {
      await pump(tester, platform: platform, size: const Size(390, 844));

      final frame = tester.getRect(find.byType(ScanFrame));
      expect(frame.center, const Offset(195, 422));
      expect(tester.getRect(find.byKey(ScanOverlay.lightKey)).top - frame.bottom, greaterThanOrEqualTo(40));
    });
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('the light stays clear of the hint on a small ${platform.name} phone', (tester) async {
      final l10n = await pump(tester, platform: platform, locale: const Locale('fr'), size: const Size(320, 568));

      final light = tester.getRect(find.byKey(ScanOverlay.lightKey));
      expect(light.bottom, lessThan(tester.getRect(find.text(l10n.scanHint)).top));
      expect(tester.takeException(), isNull);
    });
  }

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

    expect(find.byType(ScanCodeScreen), findsNothing);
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

  testWidgets('without a camera the code can be typed or pasted instead', (tester) async {
    cameraAvailable = false;
    final l10n = await pump(tester);

    await tester.tap(find.byKey(ScanCodeScreen.manualKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(EnterCodeSheet.inputKey), 'https://naddinaexpress.com/r/$sampleToken');
    await tester.pump();
    await tester.tap(find.byKey(EnterCodeSheet.submitKey));
    await tester.pumpAndSettle();

    expect(repository.attachedTokens, [sampleToken]);
    expect(find.text(l10n.attachSuccessTitle), findsOneWidget);
  });

  testWidgets('a wrong code is explained inside the sheet so it can be corrected', (tester) async {
    cameraAvailable = false;
    repository.attachFailure = referralRefusal('REFERRAL_EXPIRED');
    final l10n = await pump(tester);

    await tester.tap(find.byKey(ScanCodeScreen.manualKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(EnterCodeSheet.inputKey), sampleToken);
    await tester.pump();
    await tester.tap(find.byKey(EnterCodeSheet.submitKey));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorReferralExpired), findsOneWidget);
    expect(find.byType(EnterCodeSheet), findsOneWidget);
  });

  testWidgets('the join button waits for something to be typed', (tester) async {
    cameraAvailable = false;
    await pump(tester);

    await tester.tap(find.byKey(ScanCodeScreen.manualKey));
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
    await tester.tap(find.byKey(ScanCodeScreen.manualKey));
    await tester.pumpAndSettle();

    expect(find.byType(EnterCodeSheet), findsOneWidget);
  });

  testWidgets('the code of a table opens that table, without an account', (tester) async {
    signedIn = false;
    await pump(tester);

    scan('https://naddinaexpress.com/t/a1b2c3');
    scan('https://naddinaexpress.com/t/a1b2c3');
    await tester.pumpAndSettle();

    expect(find.byType(TableWelcomeDialog), findsOneWidget);
    expect(storefront.codesAsked, ['a1b2c3']);
    expect(repository.attachedTokens, isEmpty);

    storefront.menu = buildMenu();
    await tester.tap(find.text('See the menu'));
    await tester.pumpAndSettle();
    expect(find.byType(TableMenuScreen), findsOneWidget);
    expect(find.byType(ScanCodeScreen, skipOffstage: false), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('the camera is not visible behind the table dialog on ${platform.name}, and comes back after it', (
      tester,
    ) async {
      double cover() => tester.widget<AnimatedOpacity>(find.byKey(ScanCodeScreen.coverKey)).opacity;
      await pump(tester, platform: platform);
      expect(cover(), 0);
      scan('https://naddinaexpress.com/t/a1b2c3');
      await tester.pumpAndSettle();
      expect(cover(), 1);

      Navigator.of(tester.element(find.byType(TableWelcomeDialog))).pop();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(cover(), 0);
    });
  }

  testWidgets('closing the table dialog goes back to the scanner, which reads again a moment later', (tester) async {
    await pump(tester);
    scan('https://naddinaexpress.com/t/a1b2c3');
    await tester.pumpAndSettle();
    expect(sound.played, 1);
    expect(frameIsGreen, isTrue);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(ScanCodeScreen), findsOneWidget);

    scan('https://naddinaexpress.com/t/a1b2c3');
    await tester.pumpAndSettle();
    expect(find.byType(TableWelcomeDialog), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    expect(frameIsGreen, isFalse);
    scan('https://naddinaexpress.com/t/a1b2c3');
    await tester.pumpAndSettle();
    expect(find.byType(TableWelcomeDialog), findsOneWidget);
    expect(sound.played, 1);
  });

  testWidgets('a friend\'s invitation makes the sound once', (tester) async {
    await pump(tester);
    scan(sampleToken);
    scan(sampleToken);
    await tester.pumpAndSettle();
    expect(sound.played, 1);
  });

  testWidgets('a QR code that is not from Naddina makes no sound', (tester) async {
    await pump(tester);
    scan('https://example.com/menu');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(sound.played, 0);
    expect(frameIsGreen, isFalse);
  });

  testWidgets('an invitation asks for an account first, and is not sent without one', (tester) async {
    signedIn = false;
    await pump(tester);

    scan(sampleToken);
    await tester.pumpAndSettle();
    expect(find.byType(PhoneEntryScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(PhoneEntryScreen))).pop(false);
    await tester.pumpAndSettle();

    expect(repository.attachedTokens, isEmpty);
    expect(find.byType(ScanCodeScreen), findsNothing);
  });

  testWidgets('speaks French', (tester) async {
    await pump(tester, locale: const Locale('fr'));

    expect(find.text("QR code d'une table ou d'un ami"), findsOneWidget);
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
