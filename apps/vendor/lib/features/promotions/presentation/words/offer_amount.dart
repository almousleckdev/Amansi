import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

const _currency = 'XOF';

final offerCurrencySymbol = MoneyDto.zero(_currency).symbol;

String offerAmount(int amount, String localeName) =>
    MoneyDto(amountMinorUnits: amount, currency: _currency).format(localeName);
