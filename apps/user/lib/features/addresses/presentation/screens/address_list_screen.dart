import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/address_dto.dart';
import '../../data/browsing_source.dart';
import '../providers/address_list_provider.dart';
import '../providers/browsing_location_provider.dart';
import '../providers/chosen_address_provider.dart';
import '../providers/current_device_location_provider.dart';
import '../providers/selected_address_provider.dart';
import '../widgets/address_list_tile.dart';
import '../widgets/current_position_tile.dart';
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
    try {
      await ref.read(addressRepositoryProvider).delete(addressId);
      ref.invalidate(addressListProvider);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      }
    }
  }

  Future<bool> _confirmChange(BuildContext context, {required String title, required String message}) {
    final l10n = AppLocalizations.of(context);
    return showAmansiConfirmationDialog(
      context: context,
      title: title,
      content: message,
      confirmText: l10n.changeAddressConfirm,
      cancelText: l10n.cancelAction,
    );
  }

  Future<void> _deliverHere(BuildContext context, WidgetRef ref, AddressDto address) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmChange(
      context,
      title: l10n.deliverHereTitle,
      message: l10n.deliverHereMessage(address.fullAddress),
    );
    if (!confirmed) return;
    await ref.read(chosenAddressProvider.notifier).choose(address);
    if (context.mounted) await Navigator.of(context).maybePop();
  }

  Future<void> _followPhone(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmChange(
      context,
      title: l10n.browseAroundMeTitle,
      message: l10n.browseAroundMeMessage,
    );
    if (!confirmed) return;
    await ref.read(chosenAddressProvider.notifier).followPhone();
    if (context.mounted) await Navigator.of(context).maybePop();
  }

  Future<void> _makeDefault(BuildContext context, WidgetRef ref, AddressDto address) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmChange(
      context,
      title: l10n.makeDefaultConfirmTitle,
      message: l10n.makeDefaultConfirmMessage(address.fullAddress),
    );
    if (!confirmed) return;
    try {
      await ref.read(addressRepositoryProvider).makeDefault(address.id);
      await ref.read(chosenAddressProvider.notifier).choose(address);
      ref.invalidate(addressListProvider);
    } on ApiException catch (error) {
      if (context.mounted) {
        showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addressesAsync = ref.watch(addressListProvider);
    final phoneShared = ref.watch(currentDeviceLocationProvider).valueOrNull != null;
    final followsPhone = ref.watch(browsingLocationProvider).valueOrNull?.source == BrowsingSource.device;

    return Scaffold(
      appBar: AmansiAppBar(
        title: l10n.myAddressesTitle,
        actions: [
          AmansiTextButton(
            label: l10n.addAddressAction,
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AddressFormScreen())),
          ),
        ],
      ),
      body: addressesAsync.when(
        loading: () => const ShimmerListView(itemCount: 4),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(addressListProvider)),
        data: (addresses) {
          if (addresses.isEmpty) {
            return Center(child: Text(l10n.noSavedAddressesYet));
          }
          final inUseId = followsPhone ? null : ref.watch(selectedAddressProvider).valueOrNull?.id;
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.l),
            itemCount: addresses.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return phoneShared
                    ? CurrentPositionTile(
                        inUse: followsPhone,
                        onTap: () => followsPhone ? Navigator.of(context).maybePop() : _followPhone(context, ref),
                      )
                    : const SizedBox.shrink();
              }
              final address = addresses[index - 1];
              final inUse = address.id == inUseId;
              return AddressListTile(
                address: address,
                inUse: inUse,
                onEdit: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => AddressFormScreen(existing: address))),
                onDelete: () => _delete(context, ref, address.id),
                onMakeDefault: address.isDefault ? null : () => _makeDefault(context, ref, address),
                onDeliverHere: () => inUse ? Navigator.of(context).maybePop() : _deliverHere(context, ref, address),
              );
            },
          );
        },
      ),
    );
  }
}
