import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/address_list_provider.dart';
import '../providers/selected_address_provider.dart';
import '../widgets/address_list_tile.dart';
import 'address_form_screen.dart';

class AddressListScreen extends ConsumerWidget {
  const AddressListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, String addressId) async {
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
    await ref.read(addressRepositoryProvider).delete(addressId);
    ref.invalidate(addressListProvider);
  }

  Future<void> _makeDefault(WidgetRef ref, String addressId) async {
    await ref.read(addressRepositoryProvider).makeDefault(addressId);
    ref.invalidate(addressListProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addressesAsync = ref.watch(addressListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myAddressesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AddressFormScreen()),
        ),
        label: Text(l10n.addAddressAction),
        icon: const Icon(Icons.add),
      ),
      body: addressesAsync.when(
        loading: () => const ShimmerListView(itemCount: 4),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 8),
              Text(localizeApiError(context, error as ApiException)),
            ],
          ),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return Center(child: Text(l10n.noSavedAddressesYet));
          }
          return ListView.builder(
            itemCount: addresses.length,
            itemBuilder: (context, index) {
              final address = addresses[index];
              return AddressListTile(
                address: address,
                onEdit: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => AddressFormScreen(existing: address)),
                ),
                onDelete: () => _delete(context, ref, address.id),
                onMakeDefault: address.isDefault ? null : () => _makeDefault(ref, address.id),
                onDeliverHere: () => ref.read(selectedAddressProvider.notifier).select(address),
              );
            },
          );
        },
      ),
    );
  }
}
