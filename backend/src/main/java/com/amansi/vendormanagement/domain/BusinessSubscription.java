package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;

public final class BusinessSubscription {

    public static final int MAX_MONTHS_PER_PAYMENT = 12;

    private final UUID businessId;
    private final Money monthlyFee;
    private Instant dueAt;
    private boolean suspendedForNonPayment;
    private final Instant createdAt;
    private Instant updatedAt;
    private final long version;

    private BusinessSubscription(
            UUID businessId, Money monthlyFee, Instant dueAt, boolean suspendedForNonPayment, Instant createdAt,
            Instant updatedAt, long version) {
        this.businessId = businessId;
        this.monthlyFee = monthlyFee;
        this.dueAt = dueAt;
        this.suspendedForNonPayment = suspendedForNonPayment;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
        this.version = version;
    }

    public static BusinessSubscription start(UUID businessId, SubscriptionPolicy policy, Instant now) {
        var firstDue = now.atZone(ZoneOffset.UTC).plusMonths(policy.firstPeriodMonths()).toInstant();
        return new BusinessSubscription(
            businessId, Money.of(policy.monthlyFee(), CurrencyCode.XOF), firstDue, false, now, now, 0);
    }

    public static BusinessSubscription reconstitute(
            UUID businessId, Money monthlyFee, Instant dueAt, boolean suspendedForNonPayment, Instant createdAt,
            Instant updatedAt, long version) {
        return new BusinessSubscription(businessId, monthlyFee, dueAt, suspendedForNonPayment, createdAt, updatedAt, version);
    }

    public SubscriptionStatus status(Instant now, SubscriptionPolicy policy) {
        if (now.isBefore(dueAt)) {
            return SubscriptionStatus.CURRENT;
        }
        return now.isBefore(graceEndsAt(policy)) ? SubscriptionStatus.GRACE : SubscriptionStatus.LAPSED;
    }

    public Instant graceEndsAt(SubscriptionPolicy policy) {
        return dueAt.plus(policy.grace());
    }

    public SubscriptionPayment recordPayment(
            int months, String reference, @Nullable UUID recordedBy, Instant now, SubscriptionPolicy policy) {
        if (months < 1 || months > MAX_MONTHS_PER_PAYMENT) {
            throw new IllegalArgumentException("a payment covers 1 to " + MAX_MONTHS_PER_PAYMENT + " months");
        }
        if (reference == null || reference.isBlank() || reference.trim().length() > 120) {
            throw new IllegalArgumentException("a payment reference of 1 to 120 characters is required");
        }
        var wasLapsed = status(now, policy) == SubscriptionStatus.LAPSED;
        var periodStart = wasLapsed ? now : dueAt;
        var periodEnd = periodStart.atZone(ZoneOffset.UTC).plusMonths(months).toInstant();
        this.dueAt = periodEnd;
        this.updatedAt = now;
        return new SubscriptionPayment(
            UUID.randomUUID(), businessId, months, monthlyFee.amountMinorUnits() * months, monthlyFee.currency().name(),
            periodStart, periodEnd, now, reference.trim(), recordedBy);
    }

    public void markSuspendedForNonPayment(Instant now) {
        this.suspendedForNonPayment = true;
        this.updatedAt = now;
    }

    public void clearSuspension(Instant now) {
        this.suspendedForNonPayment = false;
        this.updatedAt = now;
    }

    public UUID businessId() {
        return businessId;
    }

    public Money monthlyFee() {
        return monthlyFee;
    }

    public Instant dueAt() {
        return dueAt;
    }

    public boolean suspendedForNonPayment() {
        return suspendedForNonPayment;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }

    public long version() {
        return version;
    }
}
