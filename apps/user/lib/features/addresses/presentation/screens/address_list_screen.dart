import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/address_list_provider.dart';
import '../providers/selected_address_provider.dart';
import '../widgets/address_list_tile.dart';
import 'address_form_screen.dart';

class AddressListScreen extends ConsumerWidget {
  const AddressListScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String addressId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.deleteAddressConfirmTitle,
      content: l10n.deleteAddressConfirmContent,
      confirmText: l10n.deleteAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(addressRepositoryProvider).delete(addressId);
      ref.invalidate(addressListProvider);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, localizeApiError(context, error));
      }
    }
  }

  Future<void> _makeDefault(
    BuildContext context,
    WidgetRef ref,
    String addressId,
  ) async {
    try {
      await ref.read(addressRepositoryProvider).makeDefault(addressId);
      ref.invalidate(addressListProvider);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, localizeApiError(context, error));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addressesAsync = ref.watch(addressListProvider);

    return Scaffold(
      appBar: AmansiAppBar(
        title: l10n.myAddressesTitle,
        actions: [
          AmansiTextButton(
            label: l10n.addAddressAction,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AddressFormScreen(),
              ),
            ),
          ),
        ],
      ),
      body: addressesAsync.when(
        loading: () => const ShimmerListView(itemCount: 4),
        error: (error, _) => ErrorRetryView(
          error: error,
          onRetry: () => ref.invalidate(addressListProvider),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return Center(child: Text(l10n.noSavedAddressesYet));
          }
          return ListView.separated(
            itemCount: addresses.length,
            separatorBuilder: (context, index) => const AmansiDivider(),
            itemBuilder: (context, index) {
              final address = addresses[index];
              return AddressListTile(
                address: address,
                onEdit: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AddressFormScreen(existing: address),
                  ),
                ),
                onDelete: () => _delete(context, ref, address.id),
                onMakeDefault: address.isDefault
                    ? null
                    : () => _makeDefault(context, ref, address.id),
                onDeliverHere: () =>
                    ref.read(selectedAddressProvider.notifier).select(address),
              );
            },
          );
        },
      ),
    );
  }
}
