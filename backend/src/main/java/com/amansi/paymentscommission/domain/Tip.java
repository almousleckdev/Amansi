package com.amansi.paymentscommission.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class Tip {

    private final UUID id;
    private final UUID orderId;
    private final String orderReference;
    private final UUID customerId;
    private final UUID driverId;
    private final UUID businessId;
    private final String businessName;
    private final Money amount;
    private TipStatus status;
    private final String provider;
    private final String providerReference;
    private @Nullable Instant capturedAt;
    private final Instant createdAt;
    private Instant updatedAt;

    private Tip(
            UUID id, UUID orderId, String orderReference, UUID customerId, UUID driverId, UUID businessId,
            String businessName, Money amount, TipStatus status, String provider, String providerReference,
            @Nullable Instant capturedAt, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.orderId = orderId;
        this.orderReference = orderReference;
        this.customerId = customerId;
        this.driverId = driverId;
        this.businessId = businessId;
        this.businessName = businessName;
        this.amount = amount;
        this.status = status;
        this.provider = provider;
        this.providerReference = providerReference;
        this.capturedAt = capturedAt;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Tip start(
            UUID id, UUID orderId, String orderReference, UUID customerId, UUID driverId, UUID businessId,
            String businessName, Money amount, String provider, String providerReference, Instant now) {
        requireAllowedAmount(amount);
        return new Tip(
            id, orderId, orderReference, customerId, driverId, businessId, businessName, amount, TipStatus.PENDING,
            provider, providerReference, null, now, now);
    }

    public static Tip reconstitute(
            UUID id, UUID orderId, String orderReference, UUID customerId, UUID driverId, UUID businessId,
            String businessName, Money amount, TipStatus status, String provider, String providerReference,
            @Nullable Instant capturedAt, Instant createdAt, Instant updatedAt) {
        return new Tip(
            id, orderId, orderReference, customerId, driverId, businessId, businessName, amount, status, provider,
            providerReference, capturedAt, createdAt, updatedAt);
    }

    public static void requireAllowedAmount(Money amount) {
        if (amount.currency() != TipPolicy.CURRENCY) {
            throw new DomainException("a tip must be in " + TipPolicy.CURRENCY, "TIP_AMOUNT_INVALID");
        }
        var units = amount.amountMinorUnits();
        if (units < TipPolicy.MIN_MINOR_UNITS || units > TipPolicy.MAX_MINOR_UNITS) {
            throw new DomainException(
                "a tip must be between %d and %d".formatted(TipPolicy.MIN_MINOR_UNITS, TipPolicy.MAX_MINOR_UNITS),
                "TIP_AMOUNT_INVALID");
        }
    }

    public void capture(Instant now) {
        if (status != TipStatus.PENDING && status != TipStatus.FAILED) {
            throw new DomainException("tip cannot move from " + status + " to " + TipStatus.CAPTURED);
        }
        this.status = TipStatus.CAPTURED;
        this.capturedAt = now;
        this.updatedAt = now;
    }

    public void fail(Instant now) {
        if (status != TipStatus.PENDING) {
            throw new DomainException("tip cannot move from " + status + " to " + TipStatus.FAILED);
        }
        this.status = TipStatus.FAILED;
        this.updatedAt = now;
    }

    public boolean matches(long amountMinorUnits, @Nullable String currency) {
        return amount.amountMinorUnits() == amountMinorUnits
            && currency != null
            && amount.currency().name().equalsIgnoreCase(currency);
    }

    public UUID id() {
        return id;
    }

    public UUID orderId() {
        return orderId;
    }

    public String orderReference() {
        return orderReference;
    }

    public UUID customerId() {
        return customerId;
    }

    public UUID driverId() {
        return driverId;
    }

    public UUID businessId() {
        return businessId;
    }

    public String businessName() {
        return businessName;
    }

    public Money amount() {
        return amount;
    }

    public TipStatus status() {
        return status;
    }

    public String provider() {
        return provider;
    }

    public String providerReference() {
        return providerReference;
    }

    public @Nullable Instant capturedAt() {
        return capturedAt;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
