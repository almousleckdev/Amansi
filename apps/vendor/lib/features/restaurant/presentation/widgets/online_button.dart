import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/restaurant_location.dart';
import '../providers/locations_provider.dart';

class OnlineButton extends ConsumerStatefulWidget {
  const OnlineButton({super.key});

  @override
  ConsumerState<OnlineButton> createState() => _OnlineButtonState();
}

class _OnlineButtonState extends ConsumerState<OnlineButton> with PeriodicRefresh, ApiActionRunner {
  @override
  Duration get refreshInterval => const Duration(seconds: 30);

  @override
  void refreshFromServer() {
    if (busy || !ref.read(appInForegroundProvider)()) return;
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      await ref.read(locationsProvider.notifier).refresh();
    } on ApiException {
      return;
    }
  }

  Future<void> _change(List<RestaurantLocation> locations) async {
    final location = locations.length == 1 ? locations.single : await _choose(locations);
    if (location == null || !mounted) return;
    if (location.online && !await _confirmOffline(location)) return;
    if (!mounted) return;
    await run(() => ref.read(locationsProvider.notifier).setOnline(location, online: !location.online));
  }

  Future<RestaurantLocation?> _choose(List<RestaurantLocation> locations) {
    final l10n = AppLocalizations.of(context);
    return showAmansiChoiceSheet(
      context: context,
      title: l10n.chooseLocationTitle,
      cancelLabel: l10n.cancelAction,
      choices: [
        for (final location in locations)
          AmansiChoice(
            value: location,
            label: location.online ? l10n.locationOnline(location.name) : l10n.locationOffline(location.name),
          ),
      ],
    );
  }

  Future<bool> _confirmOffline(RestaurantLocation location) {
    final l10n = AppLocalizations.of(context);
    return showAmansiConfirmationDialog(
      context: context,
      title: l10n.goOfflineTitle(location.name),
      content: l10n.goOfflineMessage,
      confirmText: l10n.goOfflineAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locations = ref.watch(locationsProvider).valueOrNull;
    if (locations == null || locations.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final online = locations.any((location) => location.online);
    final allowed = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.locationManage) ?? false),
    );
    return AmansiOnlinePill(
      online: online,
      label: online ? l10n.statusOnline : l10n.statusOffline,
      hint: allowed ? (online ? l10n.goOfflineAction : l10n.goOnlineAction) : null,
      onPressed: allowed && !busy ? () => _change(locations) : null,
    );
  }
}
