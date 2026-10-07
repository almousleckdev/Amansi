package com.amansi.paymentscommission.interfaces;

import jakarta.validation.constraints.Min;

public record WithdrawalRequest(@Min(1) long amountMinorUnits) {
}
