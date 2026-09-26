package com.amansi.paymentscommission.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.EnumSet;
import java.util.Set;
import java.util.UUID;

public class Payment {

    private static final String REFUND_KEY_PREFIX = "refund-";

    private final UUID id;
    private final UUID orderId;
    private final UUID customerId;
    private final UUID businessId;
    private final Money amount;
    private PaymentStatus status;
    private final String provider;
    private final String providerReference;
    private @Nullable String refundReference;
    private int refundAttempt;
    private @Nullable Instant capturedAt;
    private @Nullable Instant refundedAt;
    private final Instant createdAt;
    private Instant updatedAt;

    private Payment(
            UUID id, UUID orderId, UUID customerId, UUID businessId, Money amount, PaymentStatus status, String provider,
            String providerReference, @Nullable String refundReference, int refundAttempt, @Nullable Instant capturedAt,
            @Nullable Instant refundedAt, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.orderId = orderId;
        this.customerId = customerId;
        this.businessId = businessId;
        this.amount = amount;
        this.status = status;
        this.provider = provider;
        this.providerReference = providerReference;
        this.refundReference = refundReference;
        this.refundAttempt = refundAttempt;
        this.capturedAt = capturedAt;
        this.refundedAt = refundedAt;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Payment create(
            UUID orderId, UUID customerId, UUID businessId, Money amount, String provider, String providerReference,
            Instant now) {
        return new Payment(
            UUID.randomUUID(), orderId, customerId, businessId, amount, PaymentStatus.PENDING, provider,
            providerReference, null, 0, null, null, now, now);
    }

    public static Payment reconstitute(
            UUID id, UUID orderId, UUID customerId, UUID businessId, Money amount, PaymentStatus status, String provider,
            String providerReference, @Nullable String refundReference, int refundAttempt, @Nullable Instant capturedAt,
            @Nullable Instant refundedAt, Instant createdAt, Instant updatedAt) {
        return new Payment(
            id, orderId, customerId, businessId, amount, status, provider, providerReference, refundReference,
            refundAttempt, capturedAt, refundedAt, createdAt, updatedAt);
    }

    public void capture(Instant now) {
        requireMove(EnumSet.of(PaymentStatus.PENDING, PaymentStatus.FAILED), PaymentStatus.CAPTURED);
        this.status = PaymentStatus.CAPTURED;
        this.capturedAt = now;
        this.updatedAt = now;
    }

    public void fail(Instant now) {
        requireMove(EnumSet.of(PaymentStatus.PENDING), PaymentStatus.FAILED);
        this.status = PaymentStatus.FAILED;
        this.updatedAt = now;
    }

    public void beginRefund(Instant now) {
        requireMove(EnumSet.of(PaymentStatus.CAPTURED, PaymentStatus.REFUND_FAILED), PaymentStatus.REFUND_PENDING);
        if (status == PaymentStatus.REFUND_FAILED && refundReference != null) {
            this.refundAttempt = refundAttempt + 1;
        }
        this.status = PaymentStatus.REFUND_PENDING;
        this.refundReference = null;
        this.updatedAt = now;
    }

    public void reclaimRefund(Instant now) {
        if (status != PaymentStatus.REFUND_PENDING || refundReference != null) {
            throw transitionRefused(PaymentStatus.REFUND_PENDING);
        }
        this.updatedAt = now;
    }

    public void recordRefundReference(String reference, Instant now) {
        requireMove(
            EnumSet.of(PaymentStatus.REFUND_PENDING, PaymentStatus.REFUNDED, PaymentStatus.REFUND_FAILED),
            PaymentStatus.REFUND_PENDING);
        if (refundReference != null) {
            throw new DomainException("payment already has a refund reference");
        }
        this.refundReference = reference;
        this.updatedAt = now;
    }

    public void refundSucceeded(Instant now) {
        requireMove(EnumSet.of(PaymentStatus.REFUND_PENDING, PaymentStatus.REFUND_FAILED), PaymentStatus.REFUNDED);
        this.status = PaymentStatus.REFUNDED;
        this.refundedAt = now;
        this.updatedAt = now;
    }

    public void refundFailed(Instant now) {
        requireMove(EnumSet.of(PaymentStatus.REFUND_PENDING, PaymentStatus.REFUNDED), PaymentStatus.REFUND_FAILED);
        this.status = PaymentStatus.REFUND_FAILED;
        this.refundedAt = null;
        this.updatedAt = now;
    }

    public String refundIdempotencyKey() {
        if (refundAttempt == 0) {
            return REFUND_KEY_PREFIX + id;
        }
        return REFUND_KEY_PREFIX + id + "-" + refundAttempt;
    }

    private void requireMove(Set<PaymentStatus> allowedFrom, PaymentStatus target) {
        if (!allowedFrom.contains(status)) {
            throw transitionRefused(target);
        }
    }

    private DomainException transitionRefused(PaymentStatus target) {
        return new DomainException("payment cannot move from " + status + " to " + target);
    }

    public UUID id() {
        return id;
    }

    public UUID orderId() {
        return orderId;
    }

    public UUID customerId() {
        return customerId;
    }

    public UUID businessId() {
        return businessId;
    }

    public Money amount() {
        return amount;
    }

    public PaymentStatus status() {
        return status;
    }

    public String provider() {
        return provider;
    }

    public String providerReference() {
        return providerReference;
    }

    public @Nullable String refundReference() {
        return refundReference;
    }

    public int refundAttempt() {
        return refundAttempt;
    }

    public @Nullable Instant capturedAt() {
        return capturedAt;
    }

    public @Nullable Instant refundedAt() {
        return refundedAt;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
