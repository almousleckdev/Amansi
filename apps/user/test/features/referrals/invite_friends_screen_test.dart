import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/time/clock_provider.dart';
import 'package:user_app/features/referrals/data/referral_status.dart';
import 'package:user_app/features/referrals/data/referred_by_dto.dart';
import 'package:user_app/features/referrals/data/reward_state.dart';
import 'package:user_app/features/referrals/presentation/screens/invite_friends_screen.dart';
import 'package:user_app/features/referrals/presentation/widgets/invitation_countdown.dart';
import 'package:user_app/features/referrals/presentation/widgets/invitation_qr_card.dart';
import 'package:user_app/features/referrals/presentation/widgets/invitation_section.dart';
import 'package:user_app/features/referrals/presentation/widgets/invitation_slots.dart';
import 'package:user_app/features/referrals/presentation/widgets/invite_friends_section.dart';
import 'package:user_app/features/referrals/presentation/widgets/invite_locked_view.dart';
import 'package:user_app/features/referrals/presentation/widgets/invite_rewards_section.dart';
import 'package:user_app/features/referrals/presentation/widgets/invite_waiting_view.dart';
import 'package:user_app/features/referrals/presentation/widgets/referral_history_tile.dart';
import 'package:user_app/features/referrals/presentation/widgets/referral_reward_tile.dart';
import 'package:user_app/features/referrals/presentation/widgets/referred_by_card.dart';
import 'package:user_app/features/referrals/presentation/widgets/reward_summary_card.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../core/platform/support/fake_external_actions.dart';
import 'support/fake_referral_repository.dart';

void main() {
  late FakeReferralRepository repository;
  late FakeExternalActions actions;
  late DateTime now;

  setUp(() {
    repository = FakeReferralRepository();
    actions = FakeExternalActions();
    now = referralNow;
  });

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referralRepositoryProvider.overrideWithValue(repository),
          externalActionsProvider.overrideWithValue(actions),
          clockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(
          theme: ThemeData(platform: platform),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const InviteFriendsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(InviteFriendsScreen)));
  }

  group('before the first order', () {
    testWidgets('explains that invitations unlock after the first delivered order and offers nothing to generate', (
      tester,
    ) async {
      repository.overviewData = overviewOf(unlocked: false);

      final l10n = await pump(tester);

      expect(find.byKey(InviteLockedView.lockedKey), findsOneWidget);
      expect(find.text(l10n.inviteLockedTitle), findsOneWidget);
      expect(find.byKey(InvitationSection.generateKey), findsNothing);
      expect(find.byKey(InvitationQrCard.qrKey), findsNothing);
    });
  });

  group('creating the invitation', () {
    testWidgets('a customer who can invite sees what the invitation is for and a generate button', (tester) async {
      final l10n = await pump(tester);

      expect(find.text(l10n.inviteGenerateMessage), findsOneWidget);
      expect(find.byKey(InvitationSection.generateKey), findsOneWidget);
      expect(find.byKey(InvitationQrCard.qrKey), findsNothing);
    });

    testWidgets('generating shows the QR code with the link the backend gave', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(InvitationSection.generateKey));
      await tester.pumpAndSettle();

      expect(repository.calls, contains('create'));
      expect(
        tester.widget<InvitationQrCard>(find.byType(InvitationQrCard)).link,
        'https://naddinaexpress.com/r/$sampleToken',
      );
      expect(find.byKey(InvitationQrCard.qrKey), findsOneWidget);
      expect(find.byKey(InvitationSection.generateKey), findsNothing);
    });

    testWidgets('a refusal is explained and the screen shows the real state', (tester) async {
      repository.createFailure = referralRefusal('REFERRAL_COOLDOWN');
      final l10n = await pump(tester);
      repository.overviewData = overviewOf(nextInvitationAt: DateTime.utc(2026, 10, 20, 12));

      await tester.tap(find.byKey(InvitationSection.generateKey));
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorReferralCooldown), findsOneWidget);
      expect(find.byKey(InviteWaitingView.waitingKey), findsOneWidget);
    });
  });

  group('the QR code', () {
    testWidgets('is on the Naddina red card with the Naddina logo in the middle of a white scannable square', (
      tester,
    ) async {
      repository.overviewData = overviewOf(invitationDto: invitation());

      await pump(tester);

      final card = tester.widget<Container>(find.byKey(InvitationQrCard.cardKey));
      expect((card.decoration as BoxDecoration).color, AmansiColors.invitationRed);
      expect(
        find.descendant(of: find.byKey(InvitationQrCard.cardKey), matching: find.byType(AmansiLogo)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(InvitationQrCard.logoKey), matching: find.byType(AmansiLogo)),
        findsOneWidget,
      );
      final qrCentre = tester.getCenter(find.byKey(InvitationQrCard.qrKey));
      expect(tester.getCenter(find.byKey(InvitationQrCard.logoKey)), qrCentre);
      final qr = tester.widget<QrImageView>(find.byKey(InvitationQrCard.qrKey));
      expect(qr.errorCorrectionLevel, QrErrorCorrectLevel.H);
      expect(qr.backgroundColor, Colors.white);
      expect(qr.eyeStyle.color, isNot(Colors.white));
    });

    testWidgets('never contains a customer identifier, only the link from the backend', (tester) async {
      repository.overviewData = overviewOf(invitationDto: invitation());

      await pump(tester);

      final link = tester.widget<InvitationQrCard>(find.byType(InvitationQrCard)).link;
      expect(link, startsWith('https://naddinaexpress.com/r/'));
      expect(link, endsWith(sampleToken));
    });

    testWidgets('counts down to the expiry the backend gave', (tester) async {
      repository.overviewData = overviewOf(invitationDto: invitation());

      final l10n = await pump(tester);

      expect(tester.widget<Text>(find.byKey(InvitationCountdown.labelKey)).data, l10n.inviteExpiresIn('14d 3h'));
    });

    testWidgets('refreshes by itself when the invitation expires', (tester) async {
      repository.overviewData = overviewOf(invitationDto: invitation(expiresIn: const Duration(seconds: 20)));
      final l10n = await pump(tester);
      repository.overviewData = overviewOf(nextInvitationAt: DateTime.utc(2026, 10, 25, 12));
      now = referralNow.add(const Duration(seconds: 40));

      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();

      expect(find.byKey(InvitationQrCard.qrKey), findsNothing);
      expect(find.byKey(InviteWaitingView.waitingKey), findsOneWidget);
      expect(find.text(l10n.inviteGenerateAction), findsNothing);
    });

    testWidgets('shows how many friends joined and how many places are left', (tester) async {
      repository.overviewData = overviewOf(invitationDto: invitation(used: 2));

      final l10n = await pump(tester);

      expect(tester.widget<Text>(find.byKey(InvitationSlots.usedKey)).data, l10n.inviteSlotsUsed(2, 5));
      expect(tester.widget<Text>(find.byKey(InvitationSlots.remainingKey)).data, l10n.inviteSlotsRemaining(3));
    });

    testWidgets('can be shared as an image together with the link', (tester) async {
      repository.overviewData = overviewOf(invitationDto: invitation());
      await pump(tester);

      await tester.runAsync(() async {
        await tester.tap(find.byKey(InvitationSection.shareKey));
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump();

      expect(actions.sharedImages, hasLength(1));
      final shared = actions.sharedImages.single;
      expect(shared.text, contains('https://naddinaexpress.com/r/$sampleToken'));
      expect(shared.fileName, 'amansi-invitation.png');
      expect(shared.bytes.length, greaterThan(100));
      expect(shared.bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    });
  });

  group('downloading the QR code', () {
    testWidgets('saves the card as a PNG image to the photos and says so', (tester) async {
      repository.overviewData = overviewOf(invitationDto: invitation());
      final l10n = await pump(tester);

      await tester.runAsync(() async {
        await tester.tap(find.byKey(InvitationSection.downloadKey));
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump();

      expect(actions.savedImages, hasLength(1));
      expect(actions.savedImages.single.fileName, 'amansi-invitation.png');
      expect(actions.savedImages.single.bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      expect(actions.sharedImages, isEmpty);
      expect(find.text(l10n.inviteDownloadDone), findsOneWidget);
    });

    testWidgets('tells the customer when the image could not be saved', (tester) async {
      repository.overviewData = overviewOf(invitationDto: invitation());
      actions.canSave = false;
      final l10n = await pump(tester);

      await tester.runAsync(() async {
        await tester.tap(find.byKey(InvitationSection.downloadKey));
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump();

      expect(actions.savedImages, isEmpty);
      expect(find.text(l10n.inviteDownloadFailed), findsOneWidget);
    });

    testWidgets('is not offered when there is no active invitation', (tester) async {
      repository.overviewData = overviewOf();
      await pump(tester);

      expect(find.byKey(InvitationSection.downloadKey), findsNothing);
    });
  });

  group('limits shown from the backend', () {
    testWidgets('tells the customer when the next invitation can be created', (tester) async {
      repository.overviewData = overviewOf(nextInvitationAt: DateTime.utc(2026, 10, 20, 12));

      final l10n = await pump(tester);

      expect(find.byKey(InviteWaitingView.waitingKey), findsOneWidget);
      expect(find.text(l10n.inviteNextAt('October 20, 2026')), findsOneWidget);
      expect(find.byKey(InvitationSection.generateKey), findsNothing);
    });

    testWidgets('shows the rewards exactly as configured, never from the app', (tester) async {
      repository.overviewData = overviewOf();

      final l10n = await pump(tester);

      expect(
        tester.widget<Text>(find.byKey(RewardSummaryCard.inviterKey)).data,
        l10n.inviteYouEarn('1,000 FCFA off, on orders of 3,000 FCFA or more, valid for 30 days'),
      );
      expect(
        tester.widget<Text>(find.byKey(RewardSummaryCard.inviteeKey)).data,
        l10n.inviteFriendEarns('500 FCFA off, on orders of 2,000 FCFA or more, valid for 14 days'),
      );
    });

    testWidgets('advertises no reward when none is configured', (tester) async {
      repository.overviewData = overviewOf(inviter: null, invitee: null);

      await pump(tester);

      expect(find.byKey(RewardSummaryCard.inviterKey), findsNothing);
      expect(find.byKey(RewardSummaryCard.inviteeKey), findsNothing);
    });
  });

  group('rewards earned', () {
    testWidgets('invites the customer to earn their first reward when there is none', (tester) async {
      final l10n = await pump(tester);

      expect(find.byKey(InviteRewardsSection.emptyKey), findsOneWidget);
      expect(find.text(l10n.inviteRewardsEmpty), findsOneWidget);
    });

    testWidgets('lists each reward with its code, terms and state', (tester) async {
      repository.rewardsData = [
        reward(),
        reward(id: 'r-2', side: 'INVITEE', code: 'RFZZ99YY88', state: RewardState.used, value: 500),
        reward(id: 'r-3', code: 'RFOLD00001', state: RewardState.expired),
      ];

      final l10n = await pump(tester);

      expect(find.text('RFAB12CD34'), findsOneWidget);
      expect(find.text('RFZZ99YY88'), findsOneWidget);
      final states = tester.widgetList<Text>(find.byKey(ReferralRewardTile.stateKey)).map((text) => text.data).toList();
      expect(states, [l10n.rewardAvailable, l10n.rewardUsed, l10n.rewardExpired]);
      expect(find.text(l10n.rewardAsInviter), findsNWidgets(2));
      expect(find.text(l10n.rewardAsInvitee), findsOneWidget);
      expect(find.text(l10n.rewardUseAtCheckout), findsOneWidget);
    });

    testWidgets('copies a code so it can be entered at checkout', (tester) async {
      repository.rewardsData = [reward()];
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final l10n = await pump(tester);

      await tester.tap(find.byKey(ReferralRewardTile.copyKey));
      await tester.pumpAndSettle();

      expect(copied, 'RFAB12CD34');
      expect(find.text(l10n.rewardCodeCopied), findsOneWidget);
    });
  });

  group('friends', () {
    testWidgets('says no friend joined yet when there is none', (tester) async {
      final l10n = await pump(tester);

      expect(find.byKey(InviteFriendsSection.emptyKey), findsOneWidget);
      expect(find.text(l10n.inviteHistoryEmpty), findsOneWidget);
    });

    testWidgets('shows each friend by first name with the stage of their referral', (tester) async {
      repository.friends = [
        friend(),
        friend(id: 'f-2', name: 'Fanta', status: ReferralStatus.registered),
        friend(id: 'f-3', name: null, status: ReferralStatus.rewarded),
        friend(id: 'f-4', name: 'Issa', status: ReferralStatus.rejected),
      ];

      final l10n = await pump(tester);

      expect(find.text('Moussa'), findsOneWidget);
      expect(find.text('Fanta'), findsOneWidget);
      expect(find.text('Issa'), findsOneWidget);
      expect(find.text(l10n.inviteFriendFallback), findsOneWidget);
      final labels = tester
          .widgetList<Text>(find.byKey(ReferralHistoryTile.statusKey))
          .map((text) => text.data)
          .toList();
      expect(labels, [
        l10n.inviteStatusPending,
        l10n.inviteStatusRegistered,
        l10n.inviteStatusRewarded,
        l10n.inviteStatusRejected,
      ]);
    });

    testWidgets('loads more friends page by page', (tester) async {
      repository.historyPageSize = 2;
      repository.friends = [for (var i = 0; i < 3; i++) friend(id: 'f-$i', name: 'Friend$i')];
      await pump(tester);
      expect(find.text('Friend2'), findsNothing);

      await tester.ensureVisible(find.byKey(InviteFriendsSection.loadMoreKey));
      await tester.tap(find.byKey(InviteFriendsSection.loadMoreKey));
      await tester.pumpAndSettle();

      expect(find.text('Friend2'), findsOneWidget);
      expect(find.byKey(InviteFriendsSection.loadMoreKey), findsNothing);
    });
  });

  group('a customer who was invited', () {
    testWidgets('sees who invited them and what they will earn after their first delivered order', (tester) async {
      repository.referredByData = ReferredByDto(
        referralId: 'ref-1',
        status: ReferralStatus.pending,
        attachedAt: referralNow,
        inviterFirstName: 'Awa',
        inviteeReward: inviteePreview,
      );

      final l10n = await pump(tester);

      expect(find.byKey(ReferredByCard.cardKey), findsOneWidget);
      expect(find.text(l10n.inviteReferredByTitle('Awa')), findsOneWidget);
      expect(
        find.text(l10n.inviteReferredByPending('500 FCFA off, on orders of 2,000 FCFA or more, valid for 14 days')),
        findsOneWidget,
      );
    });

    testWidgets('is told when the reward is ready', (tester) async {
      repository.referredByData = ReferredByDto(
        referralId: 'ref-1',
        status: ReferralStatus.rewarded,
        attachedAt: referralNow,
        inviterFirstName: 'Awa',
      );

      final l10n = await pump(tester);

      expect(find.text(l10n.inviteReferredByRewarded), findsOneWidget);
    });

    testWidgets('shows no banner for someone who was never invited', (tester) async {
      await pump(tester);

      expect(find.byKey(ReferredByCard.cardKey), findsNothing);
    });
  });

  testWidgets('offers a retry when the screen cannot be loaded', (tester) async {
    repository.overviewFailure = const ApiException(kind: ApiErrorKind.network);
    await pump(tester);
    expect(find.byKey(InvitationSection.generateKey), findsNothing);

    repository.overviewFailure = null;
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.byKey(InvitationSection.generateKey), findsOneWidget);
  });

  testWidgets('has a scan button in the app bar', (tester) async {
    await pump(tester);

    expect(find.byKey(InviteFriendsScreen.scanKey), findsOneWidget);
  });

  testWidgets('speaks French', (tester) async {
    repository.overviewData = overviewOf(unlocked: false);

    await pump(tester, locale: const Locale('fr'));

    expect(find.text('Inviter des amis'), findsOneWidget);
    expect(find.text('Invitez vos amis après votre première commande'), findsOneWidget);
  });

  testWidgets('works with the iPhone style too', (tester) async {
    repository.overviewData = overviewOf(invitationDto: invitation(used: 1));
    repository.friends = [friend()];
    repository.rewardsData = [reward()];

    await pump(tester, platform: TargetPlatform.iOS);

    expect(find.byKey(InvitationQrCard.qrKey), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
