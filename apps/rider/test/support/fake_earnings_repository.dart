import 'package:amansi_network/amansi_network.dart';
import 'package:rider_app/features/earnings/data/earnings_period.dart';
import 'package:rider_app/features/earnings/data/earnings_repository.dart';
import 'package:rider_app/features/earnings/data/earnings_summary_dto.dart';
import 'package:rider_app/features/earnings/data/payout_account_dto.dart';
import 'package:rider_app/features/earnings/data/transaction_page_dto.dart';

import 'dispatch_json.dart';

class FakeEarningsRepository implements EarningsRepository {
  EarningsSummaryDto summaryState = EarningsSummaryDto.fromJson(earningsSummaryJson());
  final Map<EarningsPeriod, EarningsSummaryDto> summaryByPeriod = {};
  final List<TransactionPageDto> transactionPages = [TransactionPageDto.fromJson(transactionPageJson([]))];
  PayoutAccountDto? account;
  final List<String> calls = [];
  final List<String> withdrawalRequestIds = [];
  ApiException? failNextWith;
  Duration summaryLatency = Duration.zero;

  void _record(String call) {
    calls.add(call);
    final failure = failNextWith;
    if (failure != null) {
      failNextWith = null;
      throw failure;
    }
  }

  @override
  Future<EarningsSummaryDto> summary(EarningsPeriod period) async {
    _record('summary:${period.apiValue}');
    if (summaryLatency > Duration.zero) await Future<void>.delayed(summaryLatency);
    return summaryByPeriod[period] ?? summaryState;
  }

  @override
  Future<TransactionPageDto> transactions({int page = 0, int size = 20}) async {
    _record('transactions:$page');
    return transactionPages[page.clamp(0, transactionPages.length - 1)];
  }

  @override
  Future<void> requestWithdrawal(int amountMinorUnits, {required String requestId}) async {
    withdrawalRequestIds.add(requestId);
    _record('withdraw:$amountMinorUnits');
  }

  @override
  Future<PayoutAccountDto?> payoutAccount() async {
    _record('payoutAccount');
    return account;
  }

  @override
  Future<void> sendPayoutAccountCode() async {
    _record('sendPayoutAccountCode');
  }

  @override
  Future<PayoutAccountDto> savePayoutAccount(String accountReference, String verificationCode) async {
    _record('savePayoutAccount:$accountReference:$verificationCode');
    account = PayoutAccountDto.fromJson(payoutAccountJson(reference: accountReference));
    return account!;
  }
}
