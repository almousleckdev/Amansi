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
import '../../data/footprint_entry_dto.dart';
import '../providers/footprint_list_controller.dart';
import '../widgets/footprint_tile.dart';

class FootprintScreen extends ConsumerWidget {
  const FootprintScreen({super.key});

  static const listKey = Key('footprint_list');
  static const clearKey = Key('footprint_clear');

  Future<void> _guard(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } on ApiException catch (error) {
      if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.footprintClearConfirmTitle,
      content: l10n.footprintClearConfirmContent,
      confirmText: l10n.footprintClearAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await _guard(context, ref.read(footprintListProvider.notifier).clear);
  }

  void _open(BuildContext context, FootprintEntryDto entry) {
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
    final state = ref.watch(footprintListProvider);
    final hasItems = state.valueOrNull?.items.isNotEmpty ?? false;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(
        title: l10n.footprintTitle,
        actions: [
          if (hasItems)
            AmansiTextButton(key: clearKey, label: l10n.footprintClearAction, onPressed: () => _clear(context, ref)),
        ],
      ),
      body: state.whenKeepingData(
        loading: () => const ShimmerListView(),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(footprintListProvider)),
        data: (data) {
          if (data.items.isEmpty) {
            return Center(
              child: AmansiEmptyState(
                icon: AmansiIcons.orders,
                title: l10n.footprintEmpty,
                message: l10n.footprintEmptyMessage,
              ),
            );
          }
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 240) ref.read(footprintListProvider.notifier).loadMore();
              return false;
            },
            child: AmansiRefreshableList(
              key: listKey,
              onRefresh: () => refreshOrExplain(context, () async {
                await ref.read(currentDeviceLocationProvider.notifier).refresh();
                ref.invalidate(footprintListProvider);
                await ref.read(footprintListProvider.future);
              }),
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                for (final entry in data.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                    child: FootprintTile(
                      key: ValueKey(entry.businessId),
                      entry: entry,
                      onOpen: () => _open(context, entry),
                      onRemove: () =>
                          _guard(context, () => ref.read(footprintListProvider.notifier).remove(entry.businessId)),
                    ),
                  ),
                if (data.loadingMore) const Center(child: ShimmerCircle(diameter: 18)),
              ],
            ),
          );
        },
      ),
    );
  }
}
