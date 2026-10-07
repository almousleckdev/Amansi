package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class BusinessSubscriptionTests {

    private static final SubscriptionPolicy POLICY = new SubscriptionPolicy(10_000, 3, 1);
    private static final Instant START = Instant.parse("2026-01-15T10:00:00Z");
    private static final Instant DUE = Instant.parse("2026-02-15T10:00:00Z");
    private static final UUID BUSINESS = UUID.randomUUID();

    private static BusinessSubscription fresh() {
        return BusinessSubscription.start(BUSINESS, POLICY, START);
    }

    @Test
    void aNewSubscriptionIsTenThousandAMonthAndFirstDueAMonthAfterApproval() {
        var subscription = fresh();

        assertThat(subscription.monthlyFee().amountMinorUnits()).isEqualTo(10_000);
        assertThat(subscription.dueAt()).isEqualTo(DUE);
        assertThat(subscription.suspendedForNonPayment()).isFalse();
    }

    @Test
    void thePolicyCanMakeTheFirstPaymentDueImmediately() {
        var immediate = BusinessSubscription.start(BUSINESS, new SubscriptionPolicy(10_000, 3, 0), START);

        assertThat(immediate.dueAt()).isEqualTo(START);
        assertThat(immediate.status(START, new SubscriptionPolicy(10_000, 3, 0))).isEqualTo(SubscriptionStatus.GRACE);
    }

    @Test
    void itIsCurrentUntilTheDueDateThenInGraceForThreeDaysThenLapsed() {
        var subscription = fresh();

        assertThat(subscription.status(DUE.minusSeconds(1), POLICY)).isEqualTo(SubscriptionStatus.CURRENT);
        assertThat(subscription.status(DUE, POLICY)).isEqualTo(SubscriptionStatus.GRACE);
        assertThat(subscription.status(DUE.plusSeconds(3 * 86400 - 1), POLICY)).isEqualTo(SubscriptionStatus.GRACE);
        assertThat(subscription.status(DUE.plusSeconds(3 * 86400), POLICY)).isEqualTo(SubscriptionStatus.LAPSED);
        assertThat(subscription.graceEndsAt(POLICY)).isEqualTo(DUE.plusSeconds(3 * 86400));
    }

    @Test
    void payingBeforeTheDueDateExtendsFromTheDueDateNotFromToday() {
        var subscription = fresh();

        var payment = subscription.recordPayment(1, "OM-1001", null, DUE.minusSeconds(86400 * 5), POLICY);

        assertThat(payment.amountMinorUnits()).isEqualTo(10_000);
        assertThat(payment.periodStart()).isEqualTo(DUE);
        assertThat(subscription.dueAt()).isEqualTo(Instant.parse("2026-03-15T10:00:00Z"));
    }

    @Test
    void payingInTheGracePeriodKeepsTheBillingDay() {
        var subscription = fresh();

        subscription.recordPayment(1, "OM-1002", null, DUE.plusSeconds(2 * 86400), POLICY);

        assertThat(subscription.dueAt()).isEqualTo(Instant.parse("2026-03-15T10:00:00Z"));
    }

    @Test
    void payingAfterALapseStartsAFreshMonthFromThePaymentDate() {
        var subscription = fresh();
        var paidAt = DUE.plusSeconds(10 * 86400);

        var payment = subscription.recordPayment(1, "OM-1003", null, paidAt, POLICY);

        assertThat(payment.periodStart()).isEqualTo(paidAt);
        assertThat(subscription.dueAt()).isEqualTo(Instant.parse("2026-03-25T10:00:00Z"));
        assertThat(subscription.status(paidAt, POLICY)).isEqualTo(SubscriptionStatus.CURRENT);
    }

    @Test
    void severalMonthsCostTheMonthlyFeeEach() {
        var subscription = fresh();

        var payment = subscription.recordPayment(3, "OM-1004", null, DUE.minusSeconds(60), POLICY);

        assertThat(payment.months()).isEqualTo(3);
        assertThat(payment.amountMinorUnits()).isEqualTo(30_000);
        assertThat(subscription.dueAt()).isEqualTo(Instant.parse("2026-05-15T10:00:00Z"));
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -1, 13, 100})
    void aPaymentCoversOneToTwelveMonths(int months) {
        assertThatThrownBy(() -> fresh().recordPayment(months, "OM", null, DUE, POLICY)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aPaymentNeedsAReferenceAndKeepsItTrimmed() {
        assertThatThrownBy(() -> fresh().recordPayment(1, "  ", null, DUE, POLICY)).isInstanceOf(IllegalArgumentException.class);
        assertThat(fresh().recordPayment(1, "  OM-77  ", null, DUE, POLICY).reference()).isEqualTo("OM-77");
    }

    @Test
    void theBillingDayIsKeptAcrossMonthEnds() {
        var subscription = BusinessSubscription.start(BUSINESS, POLICY, Instant.parse("2026-01-31T08:00:00Z"));

        assertThat(subscription.dueAt()).isEqualTo(Instant.parse("2026-02-28T08:00:00Z"));
    }

    @Test
    void theFeeAndTheGraceMustBePositiveOrZero() {
        assertThatThrownBy(() -> new SubscriptionPolicy(0, 3, 1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new SubscriptionPolicy(10_000, -1, 1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new SubscriptionPolicy(10_000, 3, -1)).isInstanceOf(IllegalArgumentException.class);
    }
}
