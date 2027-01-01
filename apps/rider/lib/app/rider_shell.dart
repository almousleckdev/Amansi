import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/calls/support_after_call.dart';
import '../core/push/push_preference.dart';
import '../core/push/push_registration_provider.dart';
import '../core/push/rider_push_reactions.dart';
import '../core/session/session_controller.dart';
import '../features/dispatch/data/history_outcome.dart';
import '../features/dispatch/presentation/providers/current_delivery_controller.dart';
import '../features/dispatch/presentation/providers/current_offer_provider.dart';
import '../features/dispatch/presentation/providers/day_summary_provider.dart';
import '../features/dispatch/presentation/providers/location_heartbeat.dart';
import '../features/dispatch/presentation/providers/presence_controller.dart';
import '../features/dispatch/presentation/widgets/missed_offer_toast.dart';
import '../features/dispatch/presentation/widgets/offer_ringer.dart';
import '../features/earnings/presentation/providers/earnings_summary_provider.dart';
import '../features/earnings/presentation/providers/transaction_list_controller.dart';
import '../features/earnings/presentation/screens/earnings_screen.dart';
import '../features/guest/presentation/guest_home_screen.dart';
import '../features/guest/presentation/guest_profile_screen.dart';
import '../features/guest/presentation/guest_sign_in_tab.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/notifications/presentation/providers/unread_count_provider.dart';
import '../features/orders/presentation/providers/history_list_controller.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'rider_tab.dart';
import 'rider_tab_provider.dart';

class RiderShell extends ConsumerWidget {
  const RiderShell({super.key});

  void _refreshTab(WidgetRef ref, RiderTab tab) {
    switch (tab) {
      case RiderTab.home:
        ref.invalidate(presenceProvider);
        ref.invalidate(currentOfferProvider);
        ref.invalidate(currentDeliveryProvider);
        ref.invalidate(daySummaryProvider);
        ref.invalidate(unreadCountProvider);
      case RiderTab.orders:
        ref.invalidate(currentDeliveryProvider);
        for (final outcome in HistoryOutcome.values) {
          ref.invalidate(historyListProvider(outcome));
        }
      case RiderTab.earnings:
        ref.invalidate(earningsSummaryProvider);
        ref.invalidate(transactionListProvider);
      case RiderTab.profile:
        break;
    }
  }

  Widget _withSignedInAlerts({required bool signedIn, required bool rings, required Widget child}) => signedIn
      ? OfferRinger(
          enabled: rings,
          child: MissedOfferToast(child: SupportAfterCall(child: child)),
        )
      : child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(sessionProvider).valueOrNull == SessionState.signedIn;
    final pushAllowed = ref.watch(pushPreferenceProvider).valueOrNull ?? false;
    if (signedIn) ref.watch(locationHeartbeatProvider);
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(riderTabProvider);
    ref.listen<RiderTab>(riderTabProvider, (previous, next) {
      if (signedIn && previous != next) _refreshTab(ref, next);
    });
    final reactions = RiderPushReactions(context: context, ref: ref);
    final unread = signedIn ? ref.watch(unreadCountProvider).valueOrNull : 0;
    final unreadChats = signedIn ? ref.watch(chatUnreadProvider).valueOrNull : 0;
    return UnreadOnAppIcon(
      count: unread == null || unreadChats == null ? null : unread + unreadChats,
      presenter: ref.watch(alertPresenterProvider),
      child: PushListener(
        enabled: signedIn && pushAllowed,
        presenter: ref.watch(alertPresenterProvider),
        shouldDisplay: reactions.shouldDisplay,
        registration: ref.watch(pushRegistrationProvider),
        onArrival: reactions.onArrival,
        onTap: reactions.onTap,
        child: ChatConnectionScope(
          enabled: signedIn,
          child: CallPermissionPrompt(
            child: _withSignedInAlerts(
              signedIn: signedIn,
              rings: pushAllowed,
              child: Scaffold(
                body: IndexedStack(
                  index: tab.index,
                  children: signedIn
                      ? [const HomeScreen(), const OrdersScreen(), const EarningsScreen(), const ProfileScreen()]
                      : [
                          const GuestHomeScreen(),
                          GuestSignInTab(
                            pageTitle: l10n.ordersTabLabel,
                            icon: AmansiIcons.deliveries,
                            title: l10n.guestOrdersTitle,
                            message: l10n.guestOrdersMessage,
                          ),
                          GuestSignInTab(
                            pageTitle: l10n.earningsTabLabel,
                            icon: AmansiIcons.wallet,
                            title: l10n.guestEarningsTitle,
                            message: l10n.guestEarningsMessage,
                          ),
                          const GuestProfileScreen(),
                        ],
                ),
                bottomNavigationBar: AmansiNavBar(
                  currentIndex: tab.index,
                  onTap: (index) => ref.read(riderTabProvider.notifier).state = RiderTab.values[index],
                  items: [
                    AmansiNavItem(icon: AmansiIcons.home, label: l10n.homeTabLabel),
                    AmansiNavItem(icon: AmansiIcons.deliveries, label: l10n.ordersTabLabel),
                    AmansiNavItem(icon: AmansiIcons.wallet, label: l10n.earningsTabLabel),
                    AmansiNavItem(icon: AmansiIcons.profile, label: l10n.profileTabLabel),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
