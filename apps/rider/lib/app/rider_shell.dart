import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/push/alert_presenter_provider.dart';
import '../core/push/push_preference.dart';
import '../core/push/push_registration_provider.dart';
import '../core/session/session_controller.dart';
import '../core/session/session_state.dart';
import '../core/push/rider_push_reactions.dart';
import '../features/dispatch/presentation/providers/location_heartbeat.dart';
import '../features/earnings/presentation/screens/earnings_screen.dart';
import '../features/guest/presentation/guest_home_screen.dart';
import '../features/guest/presentation/guest_profile_screen.dart';
import '../features/guest/presentation/guest_sign_in_tab.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'rider_tab.dart';
import 'rider_tab_provider.dart';

class RiderShell extends ConsumerWidget {
  const RiderShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(sessionProvider).valueOrNull == SessionState.signedIn;
    final pushAllowed = ref.watch(pushPreferenceProvider).valueOrNull ?? false;
    if (signedIn) ref.watch(locationHeartbeatProvider);
    final l10n = AppLocalizations.of(context);
    final tab = ref.watch(riderTabProvider);
    final reactions = RiderPushReactions(context: context, ref: ref);
    return PushListener(
      enabled: signedIn && pushAllowed,
      presenter: ref.watch(alertPresenterProvider),
      shouldDisplay: reactions.shouldDisplay,
      registration: ref.watch(pushRegistrationProvider),
      onArrival: reactions.onArrival,
      onTap: reactions.onTap,
      child: ChatConnectionScope(
        enabled: signedIn,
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
    );
  }
}
