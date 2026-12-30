import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/payout_account_dto.dart';
import 'earnings_summary_provider.dart';
import 'payout_account_provider.dart';
import 'transaction_list_controller.dart';

class EarningsActions {
  const EarningsActions(this._ref);

  final Ref _ref;

  Future<void> requestWithdrawal(int amountMinorUnits, {required String requestId}) async {
    await _ref.read(earningsRepositoryProvider).requestWithdrawal(amountMinorUnits, requestId: requestId);
    refresh();
  }

  void refresh() {
    _ref.invalidate(earningsSummaryProvider);
    _ref.invalidate(transactionListProvider);
  }

  Future<void> sendPayoutAccountCode() => _ref.read(earningsRepositoryProvider).sendPayoutAccountCode();

  Future<PayoutAccountDto> savePayoutAccount(String accountReference, String verificationCode) async {
    final account = await _ref.read(earningsRepositoryProvider).savePayoutAccount(accountReference, verificationCode);
    _ref.invalidate(payoutAccountProvider);
    return account;
  }
}

final earningsActionsProvider = Provider<EarningsActions>((ref) => EarningsActions(ref));
