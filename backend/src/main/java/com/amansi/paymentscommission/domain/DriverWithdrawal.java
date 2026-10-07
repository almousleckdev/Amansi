package com.amansi.paymentscommission.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public class DriverWithdrawal {

    public static final int MAX_REASON_LENGTH = 200;

    private final UUID id;
    private final UUID driverId;
    private final Money amount;
    private WithdrawalStatus status;
    private final PayoutProvider provider;
    private final String accountReference;
    private final Instant requestedAt;
    private @Nullable Instant resolvedAt;
    private @Nullable UUID resolvedBy;
    private @Nullable String rejectReason;

    private DriverWithdrawal(
            UUID id, UUID driverId, Money amount, WithdrawalStatus status, PayoutProvider provider,
            String accountReference, Instant requestedAt, @Nullable Instant resolvedAt, @Nullable UUID resolvedBy,
            @Nullable String rejectReason) {
        this.id = id;
        this.driverId = driverId;
        this.amount = amount;
        this.status = status;
        this.provider = provider;
        this.accountReference = accountReference;
        this.requestedAt = requestedAt;
        this.resolvedAt = resolvedAt;
        this.resolvedBy = resolvedBy;
        this.rejectReason = rejectReason;
    }

    public static DriverWithdrawal request(UUID driverId, Money amount, DriverPayoutAccount account, Instant now) {
        if (amount.isZero()) {
            throw new IllegalArgumentException("a withdrawal needs an amount");
        }
        return new DriverWithdrawal(
            UUID.randomUUID(), driverId, amount, WithdrawalStatus.REQUESTED, account.provider(),
            account.accountReference(), now, null, null, null);
    }

    public static DriverWithdrawal reconstitute(
            UUID id, UUID driverId, Money amount, WithdrawalStatus status, PayoutProvider provider,
            String accountReference, Instant requestedAt, @Nullable Instant resolvedAt, @Nullable UUID resolvedBy,
            @Nullable String rejectReason) {
        return new DriverWithdrawal(
            id, driverId, amount, status, provider, accountReference, requestedAt, resolvedAt, resolvedBy,
            rejectReason);
    }

    public void markPaid(UUID adminId, Instant now) {
        requireRequested();
        status = WithdrawalStatus.PAID;
        resolvedAt = now;
        resolvedBy = adminId;
    }

    public void reject(UUID adminId, String reason, Instant now) {
        requireRequested();
        var trimmed = reason.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_REASON_LENGTH) {
            throw new IllegalArgumentException("the reason must be 1 to " + MAX_REASON_LENGTH + " characters");
        }
        status = WithdrawalStatus.REJECTED;
        resolvedAt = now;
        resolvedBy = adminId;
        rejectReason = trimmed;
    }

    private void requireRequested() {
        if (status != WithdrawalStatus.REQUESTED) {
            throw new ConflictException(
                "this withdrawal was already handled", "WITHDRAWAL_ALREADY_HANDLED", Map.of("currentStatus", status.name()));
        }
    }

    public UUID id() {
        return id;
    }

    public UUID driverId() {
        return driverId;
    }

    public Money amount() {
        return amount;
    }

    public WithdrawalStatus status() {
        return status;
    }

    public PayoutProvider provider() {
        return provider;
    }

    public String accountReference() {
        return accountReference;
    }

    public Instant requestedAt() {
        return requestedAt;
    }

    public @Nullable Instant resolvedAt() {
        return resolvedAt;
    }

    public @Nullable UUID resolvedBy() {
        return resolvedBy;
    }

    public @Nullable String rejectReason() {
        return rejectReason;
    }
}
