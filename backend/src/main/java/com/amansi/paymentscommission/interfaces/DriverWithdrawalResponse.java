package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.DriverWithdrawal;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record DriverWithdrawalResponse(
    UUID id,
    MoneyResponse amount,
    String status,
    String provider,
    String accountReference,
    Instant requestedAt,
    @Nullable Instant resolvedAt,
    @Nullable String rejectReason) {

    static DriverWithdrawalResponse from(DriverWithdrawal withdrawal) {
        return new DriverWithdrawalResponse(
            withdrawal.id(), MoneyResponse.from(withdrawal.amount()), withdrawal.status().name(),
            withdrawal.provider().name(), withdrawal.accountReference(), withdrawal.requestedAt(),
            withdrawal.resolvedAt(), withdrawal.rejectReason());
    }
}
