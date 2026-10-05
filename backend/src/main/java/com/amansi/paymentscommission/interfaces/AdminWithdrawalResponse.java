package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.DriverWithdrawal;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AdminWithdrawalResponse(
    UUID id,
    UUID driverId,
    MoneyResponse amount,
    String status,
    String provider,
    String accountReference,
    Instant requestedAt,
    @Nullable Instant resolvedAt,
    @Nullable UUID resolvedBy,
    @Nullable String rejectReason) {

    static AdminWithdrawalResponse from(DriverWithdrawal withdrawal) {
        return new AdminWithdrawalResponse(
            withdrawal.id(), withdrawal.driverId(), MoneyResponse.from(withdrawal.amount()),
            withdrawal.status().name(), withdrawal.provider().name(), withdrawal.accountReference(),
            withdrawal.requestedAt(), withdrawal.resolvedAt(), withdrawal.resolvedBy(), withdrawal.rejectReason());
    }
}
