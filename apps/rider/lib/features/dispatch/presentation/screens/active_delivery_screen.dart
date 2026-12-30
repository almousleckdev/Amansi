import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_route_point.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/driver_position_provider.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../support/presentation/providers/support_contacts_provider.dart';
import '../../../support/presentation/screens/delivery_problem_screen.dart';
import '../../data/delivery_dto.dart';
import '../actions/call_customer_action.dart';
import '../actions/call_phone_action.dart';
import '../providers/current_delivery_controller.dart';
import '../providers/presence_controller.dart';
import '../widgets/active_delivery_header.dart';
import '../widgets/arrival_proof_sheet.dart';
import '../widgets/delivery_code_failure.dart';
import '../widgets/delivery_code_sheet.dart';
import '../widgets/delivery_completed_content.dart';
import '../widgets/delivery_details_sheet.dart';
import '../widgets/delivery_route_map.dart';
import 'navigation_screen.dart';

class ActiveDeliveryScreen extends ConsumerStatefulWidget {
  const ActiveDeliveryScreen({super.key});

  @override
  ConsumerState<ActiveDeliveryScreen> createState() => _ActiveDeliveryScreenState();
}

class _ActiveDeliveryScreenState extends ConsumerState<ActiveDeliveryScreen> {
  static const _maxGiveUpReason = 200;

  static const _codeLockedCode = 'DELIVERY_CODE_LOCKED';
  static const _arrivalRefusedCodes = {'NOT_AT_DROPOFF', 'LOCATION_UNAVAILABLE'};

  static const _sheetRadius = 24.0;
  static const _initialSheetFraction = 0.42;
  static const _minSheetFraction = 0.2;
  static const _maxSheetFraction = 0.9;

  bool _busy = false;
  bool _finishing = false;
  bool _arrivalRefused = false;
  double _sheetFraction = _initialSheetFraction;

  Future<void> _chat(DeliveryDto delivery, ChatRole counterpart) async {
    final orderId = delivery.orderId;
    if (orderId == null) return;
    final failure = await ChatNavigation.openOrderChat(context, ref, orderId: orderId, counterpart: counterpart);
    if (failure != null && mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).chatUnavailableMessage, tone: AmansiMessageTone.error);
    }
  }

  int _unreadFrom(DeliveryDto delivery, ChatRole counterpart) {
    final orderId = delivery.orderId;
    if (orderId == null) return 0;
    return ref.watch(orderChatUnreadProvider((orderId: orderId, counterpart: counterpart)));
  }

  Future<void> _callSupport() async {
    final l10n = AppLocalizations.of(context);
    final phone = (await ref.read(supportContactsProvider.future)).supportPhone;
    if (phone == null) {
      if (mounted) showAmansiMessage(context, l10n.supportPhoneUnavailable, tone: AmansiMessageTone.warning);
      return;
    }
    if (mounted) await callPhone(context, ref, phone);
  }

  Future<void> _chatSupport() async {
    final failure = await ChatNavigation.openSupport(context, ref);
    if (failure != null && mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).chatUnavailableMessage, tone: AmansiMessageTone.error);
    }
  }

  Future<void> _primaryAction(DeliveryDto delivery) async {
    if (delivery.status == DeliveryStatus.arrivedAtCustomer) {
      await _askForCode();
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(currentDeliveryProvider.notifier).advance();
    } on ApiException catch (error) {
      if (!mounted) return;
      if (delivery.status == DeliveryStatus.enRouteToCustomer && _arrivalRefusedCodes.contains(error.code)) {
        setState(() => _arrivalRefused = true);
      }
      showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _closedByCustomer() {
    _finishing = false;
    final delivery = ref.read(currentDeliveryProvider);
    if (delivery.isLoading || delivery.valueOrNull != null) return false;
    _closeCancelled();
    return true;
  }

  void _closeCancelled() {
    showAmansiMessage(context, AppLocalizations.of(context).deliveryCancelledMessage, tone: AmansiMessageTone.warning);
    final screen = ModalRoute.of(context);
    Navigator.of(context)
      ..popUntil((route) => route == screen)
      ..pop();
  }

  Future<void> _askForCode() => showAmansiModalSheet<void>(
    context: context,
    builder: (sheetContext) => DeliveryCodeSheet(
      onCallSupport: _callSupport,
      onChatSupport: _chatSupport,
      onSubmit: (code) => _finish(sheetContext, () => ref.read(currentDeliveryProvider.notifier).complete(code)),
    ),
  );

  Future<void> _askForProof() => showAmansiModalSheet<void>(
    context: context,
    builder: (sheetContext) => ArrivalProofSheet(
      onCallSupport: _callSupport,
      onChatSupport: _chatSupport,
      onSubmit: (code, photoPath) =>
          _finish(sheetContext, () => ref.read(currentDeliveryProvider.notifier).completeWithProof(code, photoPath)),
    ),
  );

  Future<DeliveryCodeFailure?> _finish(BuildContext sheetContext, Future<DeliveryDto> Function() complete) async {
    try {
      _finishing = true;
      final completed = await complete();
      if (!sheetContext.mounted) return null;
      Navigator.of(sheetContext).pop();
      await _celebrate(completed);
      return null;
    } on ApiException catch (error) {
      if (!mounted || _closedByCustomer() || !sheetContext.mounted) return null;
      return DeliveryCodeFailure(message: localizeApiError(sheetContext, error), locked: error.code == _codeLockedCode);
    }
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
    final l10n = AppLocalizations.of(context);
    await showAmansiModalSheet<void>(
      context: context,
      builder: (sheetContext) => AmansiReasonSheet(
        title: l10n.giveUpReasonTitle,
        hintText: l10n.giveUpReasonHint,
        submitLabel: l10n.giveUpDeliveryAction,
        maxLength: _maxGiveUpReason,
        onSubmit: (reason) async {
          try {
            _finishing = true;
            await ref.read(currentDeliveryProvider.notifier).release(reason);
            if (!sheetContext.mounted) return null;
            Navigator.of(sheetContext).pop();
            if (mounted) Navigator.of(context).pop();
            return null;
          } on ApiException catch (error) {
            if (!mounted || _closedByCustomer()) return null;
            return sheetContext.mounted ? localizeApiError(sheetContext, error) : null;
          }
        },
      ),
    );
  }

  void _reportProblem(DeliveryDto delivery) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeliveryProblemScreen(
          deliveryId: delivery.id,
          hasBeenPickedUp: delivery.status.hasBeenPickedUp,
          onContactSupport: _chatSupport,
        ),
      ),
    );
  }

  void _openNavigation() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NavigationScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final delivery = ref.watch(currentDeliveryProvider);
    final live = ref.watch(driverPositionProvider).valueOrNull;
    final reported = ref.watch(presenceProvider).valueOrNull?.position;
    final driver = live != null
        ? MapRoutePoint(latitude: live.latitude, longitude: live.longitude)
        : reported == null
        ? null
        : MapRoutePoint(latitude: reported.latitude, longitude: reported.longitude);
    ref.listen(currentDeliveryProvider, (previous, next) {
      final wasActive = previous?.valueOrNull != null;
      if (wasActive && !next.isLoading && next.valueOrNull == null && !_finishing && mounted) {
        _closeCancelled();
      }
    });
    return Scaffold(
      backgroundColor: AmansiColors.primary,
      body: delivery.when(
        loading: () => const SafeArea(
          child: Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        ),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(currentDeliveryProvider)),
        data: (current) {
          if (current == null) return const SizedBox.shrink();
          return Column(
            children: [
              ActiveDeliveryHeader(orderReference: current.orderReference, onBack: () => Navigator.of(context).pop()),
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bottomInset = constraints.maxHeight * _sheetFraction;
                      final restaurantPhone = current.pickup.phoneNumber;
                      return NotificationListener<DraggableScrollableNotification>(
                        onNotification: (notification) {
                          setState(() => _sheetFraction = notification.extent);
                          return false;
                        },
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: DeliveryRouteMap(
                                delivery: current,
                                driverPosition: driver,
                                bottomInset: bottomInset,
                                onNavigate: _openNavigation,
                              ),
                            ),
                            DraggableScrollableSheet(
                              initialChildSize: _initialSheetFraction,
                              minChildSize: _minSheetFraction,
                              maxChildSize: _maxSheetFraction,
                              snap: true,
                              snapSizes: const [_initialSheetFraction],
                              builder: (context, controller) => DeliveryDetailsSheet(
                                controller: controller,
                                delivery: current,
                                busy: _busy,
                                onPrimaryAction: () => _primaryAction(current),
                                onConfirmWithProof:
                                    _arrivalRefused && current.status == DeliveryStatus.enRouteToCustomer
                                    ? _askForProof
                                    : null,
                                onGiveUp: _giveUp,
                                onReportProblem: () => _reportProblem(current),
                                restaurantUnread: _unreadFrom(current, ChatRole.vendor),
                                customerUnread: _unreadFrom(current, ChatRole.customer),
                                onCallRestaurant: restaurantPhone == null
                                    ? null
                                    : () => callPhone(context, ref, restaurantPhone),
                                onCallCustomer: () => callCustomer(context, ref, current),
                                onChatRestaurant: current.orderId == null
                                    ? null
                                    : () => _chat(current, ChatRole.vendor),
                                onChatCustomer: current.orderId == null
                                    ? null
                                    : () => _chat(current, ChatRole.customer),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
