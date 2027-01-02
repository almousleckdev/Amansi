import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/rider_tab.dart';
import '../../../../app/rider_tab_provider.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/providers/location_service_provider.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/delivery_dto.dart';
import '../../../notifications/presentation/providers/unread_count_provider.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../dispatch/data/offer_dto.dart';
import '../../../dispatch/presentation/providers/battery_advice_controller.dart';
import '../../../dispatch/presentation/providers/current_delivery_controller.dart';
import '../../../dispatch/presentation/providers/current_offer_provider.dart';
import '../../../dispatch/presentation/providers/day_summary_provider.dart';
import '../../../dispatch/presentation/providers/dispatch_actions.dart';
import '../../../dispatch/presentation/providers/go_online_outcome.dart';
import '../../../dispatch/presentation/providers/presence_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../dispatch/presentation/providers/location_disclosure_controller.dart';
import '../widgets/home_map.dart';
import '../widgets/location_problem_banner.dart';
import '../widgets/home_offer_section.dart';
import '../widgets/driver_profile_chip.dart';
import '../widgets/today_stats.dart';
import '../widgets/today_stats_error.dart';
import '../widgets/today_stats_skeleton.dart';
import '../../../dispatch/presentation/screens/active_delivery_screen.dart';
import '../../../dispatch/presentation/screens/offer_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const chatBadgeKey = Key('chat_unread_badge');

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _busy = false;

  Future<void> _guarded(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleOnline() => _guarded(() async {
    final presence = ref.read(presenceProvider).valueOrNull;
    if (presence == null) return;
    if (presence.isOnline) {
      await ref.read(presenceProvider.notifier).goOffline();
      return;
    }
    if (!await _locationDisclosed()) return;
    final outcome = await ref.read(presenceProvider.notifier).goOnline();
    if (mounted) await _explain(outcome);
    if (mounted && outcome == GoOnlineOutcome.online) await _adviseOnBattery();
  });

  Future<void> _adviseOnBattery() async {
    if (Theme.of(context).platform != TargetPlatform.android) return;
    if (await ref.read(batteryAdviceProvider.future)) return;
    await ref.read(batteryAdviceProvider.notifier).markShown();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final openSettings = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.batteryAdviceTitle,
      content: l10n.batteryAdviceBody,
      confirmText: l10n.batteryAdviceOpenSettings,
      cancelText: l10n.batteryAdviceLater,
    );
    if (openSettings) await ref.read(externalActionsProvider).openAppSettings();
  }

  Future<bool> _locationDisclosed() async {
    if (await ref.read(locationDisclosureProvider.future)) return true;
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    final understood = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.locationDisclosureTitle,
      content: l10n.locationDisclosureBody,
      confirmText: l10n.locationDisclosureAccept,
      cancelText: l10n.cancelAction,
    );
    if (understood) await ref.read(locationDisclosureProvider.notifier).accept();
    return understood;
  }

  Future<void> _explain(GoOnlineOutcome outcome) async {
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case GoOnlineOutcome.online:
        return;
      case GoOnlineOutcome.permissionDenied:
        showAmansiMessage(context, l10n.locationPermissionDenied, tone: AmansiMessageTone.warning);
      case GoOnlineOutcome.locationServiceOff:
        showAmansiMessage(context, l10n.locationServiceOff, tone: AmansiMessageTone.warning);
      case GoOnlineOutcome.permissionBlocked:
        final openSettings = await showAmansiConfirmationDialog(
          context: context,
          title: l10n.statusOffline,
          content: l10n.locationPermissionBlocked,
          confirmText: l10n.openSettingsAction,
          cancelText: l10n.cancelAction,
        );
        if (openSettings) await ref.read(locationServiceProvider).openAppSettings();
    }
  }

  Future<void> _accept(OfferDto offer) => _guarded(() async {
    final delivery = await ref.read(dispatchActionsProvider).acceptOffer(offer.id);
    if (mounted) _openDelivery(delivery);
  });

  Future<void> _decline(OfferDto offer) => _guarded(() => ref.read(dispatchActionsProvider).declineOffer(offer.id));

  void _refresh() {
    ref.invalidate(presenceProvider);
    ref.invalidate(currentOfferProvider);
    ref.invalidate(currentDeliveryProvider);
    ref.invalidate(daySummaryProvider);
    ref.invalidate(unreadCountProvider);
  }

  void _openProfile() {
    ref.read(riderTabProvider.notifier).state = RiderTab.profile;
  }

  void _openNotifications() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
    ref.invalidate(unreadCountProvider);
  }

  void _openOffer(OfferDto offer) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OfferScreen(offerId: offer.id)));
  }

  void _openDelivery(DeliveryDto delivery) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ActiveDeliveryScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final presence = ref.watch(presenceProvider);
    final offer = ref.watch(currentOfferProvider).valueOrNull;
    final delivery = ref.watch(currentDeliveryProvider).valueOrNull;
    final summary = ref.watch(daySummaryProvider);
    final unread = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: presence.when(
        loading: () => const SafeArea(
          child: Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        ),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(presenceProvider)),
        data: (current) => Stack(
          children: [
            Positioned.fill(
              child: HomeMap(presence: current, offer: offer),
            ),
            Positioned(
              left: AmansiSpacing.m,
              right: AmansiSpacing.m,
              top: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: AmansiSpacing.s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: DriverProfileChip(onPressed: _openProfile),
                            ),
                          ),
                          RefreshButton(onPressed: _refresh),
                          const SizedBox(width: AmansiSpacing.s),
                          AmansiNotificationBell(
                            icon: AmansiIcons.chat,
                            badgeKey: HomeScreen.chatBadgeKey,
                            tooltip: l10n.chatTooltip,
                            unreadCount: ref.watch(chatUnreadProvider).valueOrNull ?? 0,
                            onPressed: () => ChatNavigation.openList(context),
                          ),
                          const SizedBox(width: AmansiSpacing.s),
                          AmansiNotificationBell(
                            unreadCount: unread,
                            tooltip: l10n.notificationsTooltip,
                            onPressed: _openNotifications,
                          ),
                        ],
                      ),
                      const SizedBox(height: AmansiSpacing.s),
                      AmansiOnlinePill(
                        online: current.isOnline,
                        label: current.isOnline ? l10n.statusOnline : l10n.statusOffline,
                        hint: current.isOnline ? l10n.goOfflineAction : l10n.goOnlineAction,
                        onPressed: _busy ? null : _toggleOnline,
                      ),
                      const LocationProblemBanner(),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: AmansiSpacing.m,
              right: AmansiSpacing.m,
              bottom: AmansiSpacing.m,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeOfferSection(
                    presence: current,
                    offer: offer,
                    delivery: delivery,
                    busy: _busy,
                    onAccept: _accept,
                    onDecline: _decline,
                    onOpenOffer: _openOffer,
                    onOpenDelivery: _openDelivery,
                  ),
                  const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
                  GlassPanel(
                    radius: 16,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AmansiSpacing.s + AmansiSpacing.xs,
                      vertical: AmansiSpacing.xs + 2,
                    ),
                    child: Text(
                      l10n.todayTitle,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                    ),
                  ),
                  const SizedBox(height: AmansiSpacing.s),
                  summary.when(
                    skipError: true,
                    loading: () => const TodayStatsSkeleton(),
                    error: (error, _) =>
                        TodayStatsError(error: error, onRetry: () => ref.invalidate(daySummaryProvider)),
                    data: (value) => TodayStats(summary: value),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
