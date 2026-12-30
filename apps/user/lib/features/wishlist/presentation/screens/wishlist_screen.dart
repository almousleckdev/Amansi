import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../addresses/presentation/providers/current_device_location_provider.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/screens/restaurant_screen.dart';
import '../../data/wishlist_entry_dto.dart';
import '../providers/wishlist_list_controller.dart';
import '../widgets/wishlist_tile.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  static const listKey = Key('wishlist_list');

  Future<void> _remove(BuildContext context, WidgetRef ref, WishlistEntryDto entry) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(wishlistListProvider.notifier).remove(entry.businessId);
      if (context.mounted) showAmansiMessage(context, l10n.wishlistRemoved, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  void _open(BuildContext context, WishlistEntryDto entry) {
    final locationId = entry.locationId;
    if (locationId == null) {
      showAmansiMessage(context, AppLocalizations.of(context).wishlistUnavailable, tone: AmansiMessageTone.error);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RestaurantScreen(locationId: locationId)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.wishlistTitle),
      body: ref
          .watch(wishlistListProvider)
          .whenKeepingData(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(wishlistListProvider)),
            data: (state) {
              if (state.items.isEmpty) {
                return Center(
                  child: AmansiEmptyState(
                    icon: AmansiIcons.orders,
                    title: l10n.wishlistEmpty,
                    message: l10n.wishlistEmptyMessage,
                  ),
                );
              }
              return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 240) ref.read(wishlistListProvider.notifier).loadMore();
                  return false;
                },
                child: AmansiRefreshableList(
                  key: listKey,
                  onRefresh: () => refreshOrExplain(context, () async {
                    await ref.read(currentDeviceLocationProvider.notifier).refresh();
                    ref.invalidate(wishlistListProvider);
                    await ref.read(wishlistListProvider.future);
                  }),
                  padding: const EdgeInsets.all(AmansiSpacing.m),
                  children: [
                    for (final entry in state.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                        child: WishlistTile(
                          key: ValueKey(entry.businessId),
                          entry: entry,
                          onOpen: () => _open(context, entry),
                          onRemove: () => _remove(context, ref, entry),
                        ),
                      ),
                    if (state.loadingMore) const Center(child: ShimmerCircle(diameter: 18)),
                  ],
                ),
              );
            },
          ),
    );
  }
}
