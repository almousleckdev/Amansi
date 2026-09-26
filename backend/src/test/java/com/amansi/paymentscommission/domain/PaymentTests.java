package com.amansi.paymentscommission.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PaymentTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");

    private static Payment pending() {
        return Payment.create(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(),
            Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOW);
    }

    @Test
    void aNewPaymentIsPendingWithTheOrderAmount() {
        var payment = pending();

        assertThat(payment.status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(payment.amount()).isEqualTo(Money.of(6890, CurrencyCode.XOF));
        assertThat(payment.provider()).isEqualTo("STRIPE");
        assertThat(payment.providerReference()).isEqualTo("pi_1");
        assertThat(payment.refundReference()).isNull();
        assertThat(payment.capturedAt()).isNull();
        assertThat(payment.id()).isNotNull();
    }

    @Test
    void capturingRecordsWhenAndAFailedPaymentCanStillBeCaptured() {
        var payment = pending();
        payment.capture(NOW.plusSeconds(5));

        assertThat(payment.status()).isEqualTo(PaymentStatus.CAPTURED);
        assertThat(payment.capturedAt()).isEqualTo(NOW.plusSeconds(5));

        var failed = pending();
        failed.fail(NOW);
        failed.capture(NOW.plusSeconds(1));
        assertThat(failed.status()).isEqualTo(PaymentStatus.CAPTURED);
    }

    @Test
    void aCapturedPaymentCannotBeCapturedOrFailedAgain() {
        var payment = pending();
        payment.capture(NOW);

        assertThatThrownBy(() -> payment.capture(NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> payment.fail(NOW)).isInstanceOf(DomainException.class);
    }

    @Test
    void theRefundFollowsItsOwnPath() {
        var payment = pending();
        payment.capture(NOW);

        payment.beginRefund(NOW.plusSeconds(1));
        payment.recordRefundReference("re_1", NOW.plusSeconds(2));
        payment.refundSucceeded(NOW.plusSeconds(3));

        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(payment.refundReference()).isEqualTo("re_1");
        assertThat(payment.refundedAt()).isEqualTo(NOW.plusSeconds(3));
    }

    @Test
    void aFailedRefundCanBeRetried() {
        var payment = pending();
        payment.capture(NOW);
        payment.beginRefund(NOW);
        payment.refundFailed(NOW.plusSeconds(1));

        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUND_FAILED);
        payment.beginRefund(NOW.plusSeconds(2));
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUND_PENDING);
    }

    @Test
    void refundsOnlyStartFromCapturedOrRefundFailed() {
        var pending = pending();
        var refunded = pending();
        refunded.capture(NOW);
        refunded.beginRefund(NOW);
        refunded.refundSucceeded(NOW);

        assertThatThrownBy(() -> pending.beginRefund(NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> refunded.beginRefund(NOW)).isInstanceOf(DomainException.class);
    }

    @Test
    void refundOutcomesOnlyApplyToAPendingRefund() {
        var payment = pending();
        payment.capture(NOW);

        assertThatThrownBy(() -> payment.recordRefundReference("re_1", NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> payment.refundSucceeded(NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> payment.refundFailed(NOW)).isInstanceOf(DomainException.class);
    }

    @Test
    void aPendingPaymentCanBeFailedButNotOtherwise() {
        var payment = pending();
        payment.fail(NOW.plusSeconds(1));

        assertThat(payment.status()).isEqualTo(PaymentStatus.FAILED);
        assertThatThrownBy(() -> payment.fail(NOW)).isInstanceOf(DomainException.class);
    }

    @Test
    void reconstituteRestoresEveryField() {
        var id = UUID.randomUUID();
        var order = UUID.randomUUID();
        var customer = UUID.randomUUID();
        var business = UUID.randomUUID();

        var payment = Payment.reconstitute(
            id, order, customer, business, Money.of(6890, CurrencyCode.XOF), PaymentStatus.REFUNDED, "STRIPE", "pi_9",
            "re_9", NOW, NOW.plusSeconds(9), NOW.minusSeconds(5), NOW.plusSeconds(9));

        assertThat(payment.id()).isEqualTo(id);
        assertThat(payment.orderId()).isEqualTo(order);
        assertThat(payment.customerId()).isEqualTo(customer);
        assertThat(payment.businessId()).isEqualTo(business);
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(payment.refundReference()).isEqualTo("re_9");
        assertThat(payment.capturedAt()).isEqualTo(NOW);
        assertThat(payment.refundedAt()).isEqualTo(NOW.plusSeconds(9));
    }
}
