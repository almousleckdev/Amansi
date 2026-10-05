package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record DriverTransaction(
    UUID id,
    TransactionKind kind,
    String reference,
    Money amount,
    @Nullable WithdrawalStatus withdrawalStatus,
    Instant occurredAt) {
}
