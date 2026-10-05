import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/payout_account_provider.dart';
import '../widgets/payout_account_card.dart';
import '../widgets/payout_account_sheet.dart';

class PayoutAccountScreen extends ConsumerWidget {
  const PayoutAccountScreen({super.key});

  Future<void> _edit(BuildContext context, String? current) {
    return showAmansiModalSheet<void>(
      context: context,
      builder: (_) => PayoutAccountSheet(initialReference: current),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(payoutAccountProvider);
    return RiderPage(
      title: l10n.payoutAccountTitle,
      showBack: true,
      body: account.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(
          error: error is ApiException ? error : const ApiException(kind: ApiErrorKind.unknown),
          onRetry: () => ref.invalidate(payoutAccountProvider),
        ),
        data: (value) => ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            PayoutAccountCard(account: value, onEdit: () => _edit(context, value?.accountReference)),
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.payoutTestModeNote, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
