import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_dto.dart';
import '../../../orders/presentation/widgets/order_details_sheet.dart';
import '../../data/card_payment_launcher.dart';
import '../../data/payment_dto.dart';
import '../providers/payment_providers.dart';
import '../widgets/payment_countdown.dart';
import '../widgets/payment_method_tile.dart';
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
      final outcome = await ref.read(cardPaymentLauncherProvider).pay(
            publishableKey: publishableKey,
            clientSecret: started.clientSecret,
            merchantName: l10n.paymentCardMerchantName,
          );
      switch (outcome) {
        case CardPaymentOutcome.cancelled:
          _stop();
        case CardPaymentOutcome.failed:
          _fail(l10n.paymentFailed);
        case CardPaymentOutcome.succeeded:
          await _awaitConfirmation(l10n);
      }
    } on ApiException catch (error) {
      if (mounted) _fail(localizeApiError(context, error));
    }
  }

  Future<void> _awaitConfirmation(AppLocalizations l10n) async {
    for (var attempt = 0; attempt < _confirmationAttempts; attempt++) {
      final status = await ref.read(paymentRepositoryProvider).status(widget.order.id);
      if (!mounted) return;
      if (status.status == PaymentStatus.captured) {
        _stop();
        await showPaymentSuccessSheet(context, widget.order);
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
    showAmansiMessage(context, AppLocalizations.of(context).paymentExpired);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final deadline = widget.order.paymentDeadline;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(
        title: l10n.paymentTitle,
        backgroundColor: AmansiColors.surfaceMuted,
        actions: [
          AmansiTextButton(
            label: l10n.paymentOrderDetails,
            onPressed: () => showOrderDetailsSheet(context, widget.order),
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
                if (deadline != null) Center(child: PaymentCountdown(deadline: deadline, onExpired: _expired)),
                const SizedBox(height: AmansiSpacing.xs),
                Center(
                  child: Text(
                    widget.order.total.format(localeName),
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: AmansiSpacing.l),
                Text(
                  l10n.paymentMethodsTitle,
                  style: const TextStyle(color: AmansiColors.textMuted, fontSize: 15),
                ),
                const SizedBox(height: AmansiSpacing.s),
                PaymentMethodTile(
                  icon: AmansiIcons.card,
                  title: l10n.paymentMethodCard,
                  subtitle: l10n.paymentMethodCardHint,
                  selected: true,
                  enabled: true,
                ),
                const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
                PaymentMethodTile(
                  icon: AmansiIcons.mobileMoney,
                  title: l10n.paymentMethodOrangeMoney,
                  selected: false,
                  enabled: false,
                  badge: l10n.paymentMethodComingSoon,
                ),
                const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
                PaymentMethodTile(
                  icon: AmansiIcons.mobileMoney,
                  title: l10n.paymentMethodMoovMoney,
                  selected: false,
                  enabled: false,
                  badge: l10n.paymentMethodComingSoon,
                ),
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
                    Text(_errorText!, textAlign: TextAlign.center, style: const TextStyle(color: AmansiColors.danger)),
                    const SizedBox(height: AmansiSpacing.s),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: AmansiButton(
                      label: l10n.paymentConfirm,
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
