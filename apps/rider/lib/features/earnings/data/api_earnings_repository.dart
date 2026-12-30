import 'package:amansi_network/amansi_network.dart';

import 'earnings_period.dart';
import 'earnings_repository.dart';
import 'earnings_summary_dto.dart';
import 'payout_account_dto.dart';
import 'transaction_page_dto.dart';

class ApiEarningsRepository implements EarningsRepository {
  ApiEarningsRepository(this._client);

  final ApiClient _client;

  @override
  Future<EarningsSummaryDto> summary(EarningsPeriod period) async => EarningsSummaryDto.fromJson(
    (await _client.get('/api/v1/driver/earnings/summary', queryParameters: {'period': period.apiValue})).data
        as Map<String, dynamic>,
  );

  @override
  Future<TransactionPageDto> transactions({int page = 0, int size = 20}) async => TransactionPageDto.fromJson(
    (await _client.get('/api/v1/driver/earnings/transactions', queryParameters: {'page': page, 'size': size})).data
        as Map<String, dynamic>,
  );

  @override
  Future<void> requestWithdrawal(int amountMinorUnits, {required String requestId}) async {
    await _client.post(
      '/api/v1/driver/withdrawals',
      data: {'amountMinorUnits': amountMinorUnits, 'requestId': requestId},
    );
  }

  @override
  Future<PayoutAccountDto?> payoutAccount() async {
    final response = await _client.get('/api/v1/driver/payout-account');
    return response.statusCode == 204 ? null : PayoutAccountDto.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> sendPayoutAccountCode() async {
    await _client.post('/api/v1/driver/payout-account/code');
  }

  @override
  Future<PayoutAccountDto> savePayoutAccount(String accountReference, String verificationCode) async =>
      PayoutAccountDto.fromJson(
        (await _client.put(
              '/api/v1/driver/payout-account',
              data: {'accountReference': accountReference, 'verificationCode': verificationCode},
            )).data
            as Map<String, dynamic>,
      );
}
