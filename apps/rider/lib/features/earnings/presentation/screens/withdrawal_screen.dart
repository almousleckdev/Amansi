import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/earnings_period.dart';
import '../providers/earnings_actions.dart';
import '../providers/earnings_summary_provider.dart';
import '../providers/payout_account_provider.dart';
import '../widgets/amount_chip.dart';
import 'payout_account_screen.dart';

class WithdrawalScreen extends ConsumerStatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  ConsumerState<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends ConsumerState<WithdrawalScreen> {
  static const _presets = [5000, 10000, 20000];

  final _controller = TextEditingController();
  late final String _requestId = ref.read(requestIdGeneratorProvider).next();
  int? _preset;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _amount => _controller.text.isNotEmpty ? int.tryParse(_controller.text) : _preset;

  Future<void> _submit() async {
    final amount = _amount;
    if (amount == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(earningsActionsProvider).requestWithdrawal(amount, requestId: _requestId);
      if (!mounted) return;
      showAmansiMessage(context, AppLocalizations.of(context).withdrawalSentMessage, tone: AmansiMessageTone.success);
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
        if (error.code == 'REQUEST_ALREADY_USED') Navigator.of(context).pop();
      }
    }
  }

  void _openPayoutAccount() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PayoutAccountScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final summary = ref.watch(earningsSummaryProvider(EarningsPeriod.today));
    final account = ref.watch(payoutAccountProvider);
    return RiderPage(
      title: l10n.withdrawalTitle,
      showBack: true,
      body: summary.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(earningsSummaryProvider)),
        data: (value) {
          final amount = _amount;
          final hasAccount = account.valueOrNull != null;
          final valid =
              amount != null &&
              amount >= value.minimumWithdrawal.amountMinorUnits &&
              amount <= value.available.amountMinorUnits;
          return ListView(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            children: [
              Container(
                padding: const EdgeInsets.all(AmansiSpacing.m),
                decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    const AmansiIconBadge(icon: AmansiIcons.time, size: 48, color: AmansiColors.success),
                    const SizedBox(width: AmansiSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.availableBalance, style: const TextStyle(color: AmansiColors.textMuted)),
                          Text(
                            value.available.formatWithCode(localeName),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AmansiColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AmansiSpacing.l),
              Text(
                l10n.amountToWithdraw,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
              ),
              const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
              Row(
                children: [
                  for (final (index, preset) in _presets.indexed) ...[
                    if (index > 0) const SizedBox(width: AmansiSpacing.s),
                    Expanded(
                      child: AmountChip(
                        label: MoneyDto(amountMinorUnits: preset, currency: 'XOF').formatAmount(localeName),
                        selected: _controller.text.isEmpty && _preset == preset,
                        onPressed: preset > value.available.amountMinorUnits
                            ? null
                            : () => setState(() {
                                _controller.clear();
                                _preset = preset;
                              }),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AmansiSpacing.m),
              AmansiInput(
                hintText: l10n.otherAmount,
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AmansiInputStyle.plain,
                suffix: const Padding(
                  padding: EdgeInsets.only(right: AmansiSpacing.m),
                  child: Text('XOF', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                onChanged: (_) => setState(() => _preset = null),
              ),
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                l10n.withdrawalMinimum(value.minimumWithdrawal.formatWithCode(localeName)),
                style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
              ),
              const SizedBox(height: AmansiSpacing.l),
              AmansiButton(
                label: hasAccount ? l10n.requestWithdrawalAction : l10n.addPayoutAccountAction,
                loading: _busy,
                onPressed: hasAccount ? (valid ? _submit : null) : _openPayoutAccount,
              ),
              const SizedBox(height: AmansiSpacing.m),
              if (hasAccount)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AmansiIcon(AmansiIcons.card, size: 18, color: AmansiColors.textMuted),
                    const SizedBox(width: AmansiSpacing.s),
                    Flexible(
                      child: Text(
                        l10n.paidViaProvider('Stripe'),
                        style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
