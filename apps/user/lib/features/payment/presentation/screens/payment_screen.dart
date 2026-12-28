import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_dto.dart';
import '../../../orders/presentation/providers/active_order_id_provider.dart';
import '../../../orders/presentation/screens/order_preparing_screen.dart';
import '../../../orders/presentation/widgets/order_details_dialog.dart';
import '../../data/card_payment_outcome.dart';
import '../../data/payment_status.dart';
import '../../data/payment_method.dart';
import '../providers/payment_providers.dart';
import '../widgets/payment_countdown.dart';
import '../widgets/payment_amount.dart';
import '../widgets/payment_methods_card.dart';
import '../widgets/payment_success_sheet.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.order});

  final OrderDto order;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  static const _confirmationAttempts = 15;
  static const _confirmationInterval = Duration(seconds: 1);

  PaymentMethod _method = PaymentMethod.card;
  bool _paying = false;
  String? _errorText;

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _paying = true;
      _errorText = null;
    });
    try {
      final started = await ref.read(paymentRepositoryProvider).start(widget.order.id);
      final publishableKey = started.publishableKey;
      if (publishableKey == null) {
        _fail(l10n.paymentUnavailable);
        return;
      }
      final result = await ref
          .read(cardPaymentLauncherProvider)
          .pay(
            publishableKey: publishableKey,
            clientSecret: started.clientSecret,
            merchantName: l10n.paymentCardMerchantName,
          );
      switch (result.outcome) {
        case CardPaymentOutcome.cancelled:
          _stop();
        case CardPaymentOutcome.failed:
          _fail(result.failureMessage ?? l10n.paymentFailed);
        case CardPaymentOutcome.succeeded:
          await _awaitConfirmation(l10n);
      }
    } on ApiException catch (error) {
      if (mounted) _fail(localizeApiError(context, error));
    }
  }

  Future<void> _awaitConfirmation(AppLocalizations l10n) async {
    for (var attempt = 0; attempt < _confirmationAttempts; attempt++) {
      final status = await ref.read(paymentRepositoryProvider).confirm(widget.order.id);
      if (!mounted) return;
      if (status.status == PaymentStatus.captured) {
        _stop();
        await _showSuccess(l10n);
        return;
      }
      if (status.status == PaymentStatus.failed) {
        _fail(l10n.paymentFailed);
        return;
      }
      await Future<void>.delayed(_confirmationInterval);
    }
    if (mounted) _fail(l10n.paymentPending);
  }

  Future<void> _showSuccess(AppLocalizations l10n) async {
    await showPaymentSuccessSheet(context, order: widget.order, methodName: methodName(l10n, _method));
    if (!mounted) return;
    ref.invalidate(activeOrderIdProvider);
    await Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => OrderPreparingScreen(order: widget.order)));
  }

  void _select(PaymentMethod method) {
    if (method.isAvailable) {
      setState(() => _method = method);
      return;
    }
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(
      context,
      l10n.paymentMethodComingSoonMessage(methodName(l10n, method)),
      tone: AmansiMessageTone.info,
    );
  }

  void _stop() {
    if (mounted) setState(() => _paying = false);
  }

  void _fail(String message) {
    if (mounted) {
      setState(() {
        _paying = false;
        _errorText = message;
      });
    }
  }

  void _expired() {
    showAmansiMessage(context, AppLocalizations.of(context).paymentExpired, tone: AmansiMessageTone.warning);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final deadline = widget.order.paymentDeadline;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(
        title: l10n.paymentTitle,
        backgroundColor: AmansiColors.surfaceMuted,
        actions: [
          AmansiTextButton(
            label: l10n.paymentOrderDetails,
            color: AmansiColors.textPrimary,
            onPressed: () => showOrderDetailsDialog(context, widget.order),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                const SizedBox(height: AmansiSpacing.s),
                if (deadline != null)
                  Center(
                    child: PaymentCountdown(deadline: deadline, onExpired: _expired),
                  ),
                const SizedBox(height: AmansiSpacing.xs),
                PaymentAmount(money: widget.order.total, localeName: localeName),
                const SizedBox(height: AmansiSpacing.l),
                Text(l10n.paymentMethodsTitle, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
                const SizedBox(height: AmansiSpacing.s),
                PaymentMethodsCard(selected: _method, onTap: _select),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.m),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_errorText != null) ...[
                    Text(
                      _errorText!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AmansiColors.danger),
                    ),
                    const SizedBox(height: AmansiSpacing.s),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: AmansiButton(
                      label: l10n.paymentConfirm,
                      pill: true,
                      loading: _paying,
                      onPressed: _paying ? null : _confirm,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
