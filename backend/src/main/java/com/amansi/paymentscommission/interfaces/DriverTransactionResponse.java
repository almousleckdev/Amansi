package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.DriverTransaction;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record DriverTransactionResponse(
    UUID id, String kind, String reference, MoneyResponse amount, @Nullable String withdrawalStatus, Instant occurredAt) {

    static DriverTransactionResponse from(DriverTransaction transaction) {
        return new DriverTransactionResponse(
            transaction.id(), transaction.kind().name(), transaction.reference(),
            MoneyResponse.from(transaction.amount()),
            transaction.withdrawalStatus() == null ? null : transaction.withdrawalStatus().name(),
            transaction.occurredAt());
    }
}
