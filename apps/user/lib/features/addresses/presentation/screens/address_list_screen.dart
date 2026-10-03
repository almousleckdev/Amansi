import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/screens/phone_entry_screen.dart';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeApiError(context, error))),
        );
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeApiError(context, error))),
        );
      }
    }
  }

  Future<void> _logInAgain(BuildContext context, WidgetRef ref) async {
    await ref.read(authTokenStoreProvider).clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const PhoneEntryScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addressesAsync = ref.watch(addressListProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: const AmansiBackButton(),
        title: Text(
          l10n.myAddressesTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AddressFormScreen()),
            ),
            child: Text(l10n.addAddressAction),
          ),
        ],
      ),
      body: addressesAsync.when(
        loading: () => const ShimmerListView(itemCount: 4),
        error: (error, _) {
          final isApiException = error is ApiException;
          final message = isApiException
              ? localizeApiError(context, error)
              : l10n.errorGeneric;
          final isSessionExpired =
              isApiException && error.kind == ApiErrorKind.sessionExpired;
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40),
                const SizedBox(height: 8),
                Text(message),
                const SizedBox(height: 12),
                if (isSessionExpired)
                  AmansiButton(
                    label: l10n.logInAgainAction,
                    onPressed: () => _logInAgain(context, ref),
                  )
                else
                  AmansiButton(
                    label: l10n.tryAgainAction,
                    onPressed: () => ref.invalidate(addressListProvider),
                  ),
              ],
            ),
          );
        },
        data: (addresses) {
          if (addresses.isEmpty) {
            return Center(child: Text(l10n.noSavedAddressesYet));
          }
          return ListView.separated(
            itemCount: addresses.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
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
