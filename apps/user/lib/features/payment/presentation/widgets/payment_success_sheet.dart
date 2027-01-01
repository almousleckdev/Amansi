import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

Future<void> showPaymentSuccessSheet(BuildContext context, {required MoneyDto total, required String methodName}) {
  return showAmansiModalSheet<void>(
    context: context,
    backgroundColor: AmansiColors.surfaceMuted,
    topRadius: PaymentSuccessSheet.topRadius,
    builder: (_) => PaymentSuccessSheet(total: total, methodName: methodName),
  );
}

class PaymentSuccessSheet extends StatelessWidget {
  const PaymentSuccessSheet({super.key, required this.total, required this.methodName});

  static const topRadius = 28.0;
  static const _heightFactor = 0.6;

  final MoneyDto total;
  final String methodName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * _heightFactor,
      child: DefaultTextStyle.merge(
        style: const TextStyle(decoration: TextDecoration.none, fontWeight: FontWeight.w400),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.xl, AmansiSpacing.m, AmansiSpacing.m),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${l10n.paymentSuccessTitle} ${total.format(localeName)}',
                  maxLines: 1,
                  style: const TextStyle(color: AmansiColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: AmansiSpacing.s),
              Text(methodName, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
              const SizedBox(height: AmansiSpacing.l),
              Container(
                padding: const EdgeInsets.all(AmansiSpacing.m),
                decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const AmansiIconBadge(icon: AmansiIcons.done, size: 44, color: AmansiColors.success),
                    const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
                    Expanded(
                      child: Text(
                        l10n.paymentSuccessMessage,
                        style: const TextStyle(
                          color: AmansiColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  label: l10n.paymentDoneAction,
                  pill: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
