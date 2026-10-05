import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_dto.dart';
import '../../data/delivery_status.dart';
import '../providers/current_delivery_controller.dart';
import '../providers/presence_controller.dart';
import '../widgets/active_delivery_header.dart';
import '../widgets/delivery_action_label.dart';
import '../widgets/delivery_code_sheet.dart';
import '../widgets/delivery_completed_content.dart';
import '../widgets/delivery_party_row.dart';
import '../widgets/delivery_route_map.dart';
import '../widgets/delivery_step_index.dart';
import '../widgets/delivery_stepper.dart';
import '../widgets/give_up_reason_sheet.dart';
import 'navigation_screen.dart';

class ActiveDeliveryScreen extends ConsumerStatefulWidget {
  const ActiveDeliveryScreen({super.key});

  @override
  ConsumerState<ActiveDeliveryScreen> createState() => _ActiveDeliveryScreenState();
}

class _ActiveDeliveryScreenState extends ConsumerState<ActiveDeliveryScreen> {
  static const _sheetRadius = 24.0;

  bool _busy = false;

  Future<void> _call(String? phoneNumber) async {
    if (phoneNumber == null) return;
    final opened = await ref.read(externalActionsProvider).call(phoneNumber);
    if (!opened && mounted) showAmansiMessage(context, AppLocalizations.of(context).callFailed);
  }

  Future<void> _primaryAction(DeliveryDto delivery) async {
    if (delivery.status == DeliveryStatus.arrivedAtCustomer) {
      await _askForCode(delivery);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(currentDeliveryProvider.notifier).advance();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _askForCode(DeliveryDto delivery) async {
    await showAmansiModalSheet<void>(
      context: context,
      builder: (sheetContext) => DeliveryCodeSheet(
        onSubmit: (code) async {
          try {
            final completed = await ref.read(currentDeliveryProvider.notifier).complete(code);
            if (!sheetContext.mounted) return null;
            Navigator.of(sheetContext).pop();
            await _celebrate(completed);
            return null;
          } on ApiException catch (error) {
            return sheetContext.mounted ? localizeApiError(sheetContext, error) : null;
          }
        },
      ),
    );
  }

  Future<void> _celebrate(DeliveryDto completed) async {
    if (!mounted) return;
    await showAmansiContentDialog(
      context: context,
      builder: (_) => DeliveryCompletedContent(earning: completed.driverEarning),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _giveUp() async {
    await showAmansiModalSheet<void>(
      context: context,
      builder: (sheetContext) => GiveUpReasonSheet(
        onSubmit: (reason) async {
          try {
            await ref.read(currentDeliveryProvider.notifier).release(reason);
            if (!sheetContext.mounted) return null;
            Navigator.of(sheetContext).pop();
            if (mounted) Navigator.of(context).pop();
            return null;
          } on ApiException catch (error) {
            return sheetContext.mounted ? localizeApiError(sheetContext, error) : null;
          }
        },
      ),
    );
  }

  void _openNavigation() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NavigationScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final delivery = ref.watch(currentDeliveryProvider);
    final presence = ref.watch(presenceProvider).valueOrNull;
    return Scaffold(
      backgroundColor: AmansiColors.primary,
      body: delivery.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(currentDeliveryProvider)),
        data: (current) {
          if (current == null) return const SizedBox.shrink();
          return Column(
            children: [
              ActiveDeliveryHeader(orderReference: current.orderReference, onBack: () => Navigator.of(context).pop()),
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
                  child: ColoredBox(
                    color: AmansiColors.surface,
                    child: ListView(
                      padding: const EdgeInsets.all(AmansiSpacing.m),
                      children: [
                        DeliveryStepper(currentStep: deliveryStepIndex(current.status)),
                        const SizedBox(height: AmansiSpacing.m),
                        DeliveryRouteMap(
                          delivery: current,
                          driverPosition: presence?.position,
                          onNavigate: _openNavigation,
                        ),
                        const SizedBox(height: AmansiSpacing.m),
                        DeliveryPartyRow(
                          icon: AmansiIcons.restaurant,
                          role: l10n.restaurantLabel,
                          name: current.pickup.name,
                          leg: current.status.headsToCustomer ? null : current.remaining,
                          onCall: current.pickup.phoneNumber == null ? null : () => _call(current.pickup.phoneNumber),
                        ),
                        const AmansiDivider(spacing: AmansiSpacing.m),
                        DeliveryPartyRow(
                          icon: AmansiIcons.profile,
                          role: l10n.clientLabel,
                          name: current.dropoff.recipientName ?? current.dropoff.landmark,
                          leg: current.status.headsToCustomer ? current.remaining : current.delivery,
                          onCall: current.dropoff.recipientPhone == null
                              ? null
                              : () => _call(current.dropoff.recipientPhone),
                        ),
                        if (current.dropoff.note != null) ...[
                          const AmansiDivider(spacing: AmansiSpacing.m),
                          Text(
                            l10n.deliveryInstructionsTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AmansiColors.primary,
                            ),
                          ),
                          const SizedBox(height: AmansiSpacing.xs),
                          Text(current.dropoff.note!, style: const TextStyle(color: AmansiColors.textMuted)),
                        ],
                        const SizedBox(height: AmansiSpacing.l),
                        AmansiButton(
                          label: deliveryActionLabel(l10n, current.status),
                          pill: true,
                          loading: _busy,
                          onPressed: () => _primaryAction(current),
                        ),
                        if (current.status.canBeGivenUp)
                          Center(
                            child: AmansiTextButton(
                              label: l10n.giveUpDeliveryAction,
                              color: AmansiColors.danger,
                              onPressed: _giveUp,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
