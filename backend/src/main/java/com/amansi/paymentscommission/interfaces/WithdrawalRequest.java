package com.amansi.paymentscommission.interfaces;

import jakarta.validation.constraints.Min;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record WithdrawalRequest(@Min(1) long amountMinorUnits, @Nullable UUID requestId) {
}
