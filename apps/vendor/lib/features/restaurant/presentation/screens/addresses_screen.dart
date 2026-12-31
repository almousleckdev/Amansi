import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../bookings/presentation/providers/operating_today_provider.dart';
import '../../data/restaurant_location.dart';
import '../providers/locations_provider.dart';
import '../widgets/location_card.dart';
import 'new_address_screen.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Widget _list(BuildContext context, WidgetRef ref, List<RestaurantLocation> locations, bool canChange) {
    final l10n = AppLocalizations.of(context);
    return AmansiRefreshableList(
      onRefresh: ref.read(locationsProvider.notifier).refreshQuietly,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        if (locations.isEmpty)
          AmansiEmptyState(icon: AmansiIcons.place, title: l10n.noAddressTitle, message: l10n.noAddressMessage),
        for (final location in locations)
          Padding(
            key: ValueKey(location.id),
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: LocationCard(location: location, canChange: canChange, today: ref.watch(operatingTodayProvider)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canChange = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.locationManage) ?? false),
    );
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.addressesTitle),
      body: ref
          .watch(locationsProvider)
          .when(
            loading: () => const ShimmerListView(),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(locationsProvider)),
            data: (locations) => _list(context, ref, locations, canChange),
          ),
      bottomNavigationBar: canChange
          ? BottomActionBar(
              child: ActionButton(
                label: l10n.addAddressAction,
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NewAddressScreen())),
              ),
            )
          : null,
    );
  }
}
