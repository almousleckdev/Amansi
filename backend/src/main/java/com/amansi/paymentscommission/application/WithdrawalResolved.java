package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.WithdrawalStatus;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record WithdrawalResolved(
    UUID withdrawalId, UUID driverId, WithdrawalStatus status, Money amount, @Nullable String reason) {
}
