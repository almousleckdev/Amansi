import 'earnings_period.dart';
import 'earnings_summary_dto.dart';
import 'payout_account_dto.dart';
import 'transaction_page_dto.dart';

abstract interface class EarningsRepository {
  Future<EarningsSummaryDto> summary(EarningsPeriod period);

  Future<TransactionPageDto> transactions({int page = 0, int size = 20});

  Future<void> requestWithdrawal(int amountMinorUnits, {required String requestId});

  Future<PayoutAccountDto?> payoutAccount();

  Future<void> sendPayoutAccountCode();

  Future<PayoutAccountDto> savePayoutAccount(String accountReference, String verificationCode);
}
