import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/location_service_provider.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/delivery_dto.dart';
import '../../../notifications/presentation/providers/unread_count_provider.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../dispatch/data/offer_dto.dart';
import '../../../dispatch/presentation/providers/current_delivery_controller.dart';
import '../../../dispatch/presentation/providers/current_offer_provider.dart';
import '../../../dispatch/presentation/providers/day_summary_provider.dart';
import '../../../dispatch/presentation/providers/dispatch_actions.dart';
import '../../../dispatch/presentation/providers/go_online_outcome.dart';
import '../../../dispatch/presentation/providers/presence_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../widgets/home_map.dart';
import '../widgets/online_status_pill.dart';
import '../widgets/home_offer_section.dart';
import '../widgets/rider_header.dart';
import '../widgets/today_stats.dart';
import '../widgets/today_stats_skeleton.dart';
import '../../../dispatch/presentation/screens/active_delivery_screen.dart';
import '../../../dispatch/presentation/screens/offer_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _sheetRadius = 24.0;

  bool _busy = false;

  Future<void> _guarded(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error));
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
    final outcome = await ref.read(presenceProvider.notifier).goOnline();
    if (mounted) await _explain(outcome);
  });

  Future<void> _explain(GoOnlineOutcome outcome) async {
    final l10n = AppLocalizations.of(context);
    switch (outcome) {
      case GoOnlineOutcome.online:
        return;
      case GoOnlineOutcome.permissionDenied:
        showAmansiMessage(context, l10n.locationPermissionDenied);
      case GoOnlineOutcome.locationServiceOff:
        showAmansiMessage(context, l10n.locationServiceOff);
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
    final unread = (ref.watch(unreadCountProvider).valueOrNull ?? 0) > 0;
    return Scaffold(
      backgroundColor: AmansiColors.primary,
      body: Column(
        children: [
          RiderHeader(onOpenNotifications: _openNotifications, hasUnreadNotifications: unread),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
              child: ColoredBox(
                color: AmansiColors.surfaceMuted,
                child: presence.when(
                  loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
                  error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(presenceProvider)),
                  data: (current) => Stack(
                    children: [
                      Positioned.fill(
                        child: HomeMap(presence: current, offer: offer),
                      ),
                      Positioned(
                        left: AmansiSpacing.m,
                        top: AmansiSpacing.m,
                        child: OnlineStatusPill(online: current.isOnline, busy: _busy, onPressed: _toggleOnline),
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
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AmansiColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AmansiSpacing.s),
                            summary.when(
                              loading: () => const TodayStatsSkeleton(),
                              error: (_, _) => const TodayStatsSkeleton(),
                              data: (value) => TodayStats(summary: value),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
