package com.amansi.paymentscommission.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;

import java.time.Instant;
import java.util.Arrays;
import java.util.EnumSet;
import java.util.Set;
import java.util.UUID;
import java.util.function.BiConsumer;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PaymentTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final Instant EARLIER = NOW.minusSeconds(60);

    enum Operation {
        CAPTURE(PaymentStatus.CAPTURED, EnumSet.of(PaymentStatus.PENDING, PaymentStatus.FAILED),
            (payment, now) -> payment.capture(now)),
        FAIL(PaymentStatus.FAILED, EnumSet.of(PaymentStatus.PENDING), (payment, now) -> payment.fail(now)),
        BEGIN_REFUND(PaymentStatus.REFUND_PENDING, EnumSet.of(PaymentStatus.CAPTURED, PaymentStatus.REFUND_FAILED),
            (payment, now) -> payment.beginRefund(now)),
        RECLAIM_REFUND(PaymentStatus.REFUND_PENDING, EnumSet.of(PaymentStatus.REFUND_PENDING),
            (payment, now) -> payment.reclaimRefund(now)),
        RECORD_REFUND_REFERENCE(PaymentStatus.REFUND_PENDING,
            EnumSet.of(PaymentStatus.REFUND_PENDING, PaymentStatus.REFUNDED, PaymentStatus.REFUND_FAILED),
            (payment, now) -> payment.recordRefundReference("re_new", now)),
        REFUND_SUCCEEDED(PaymentStatus.REFUNDED, EnumSet.of(PaymentStatus.REFUND_PENDING, PaymentStatus.REFUND_FAILED),
            (payment, now) -> payment.refundSucceeded(now)),
        REFUND_FAILED(PaymentStatus.REFUND_FAILED, EnumSet.of(PaymentStatus.REFUND_PENDING, PaymentStatus.REFUNDED),
            (payment, now) -> payment.refundFailed(now));

        private final PaymentStatus target;
        private final Set<PaymentStatus> allowedFrom;
        private final BiConsumer<Payment, Instant> apply;

        Operation(PaymentStatus target, Set<PaymentStatus> allowedFrom, BiConsumer<Payment, Instant> apply) {
            this.target = target;
            this.allowedFrom = allowedFrom;
            this.apply = apply;
        }

        boolean changesStatus() {
            return this != RECLAIM_REFUND && this != RECORD_REFUND_REFERENCE;
        }
    }

    private static Payment pending() {
        return Payment.create(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(),
            Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOW);
    }

    private static Payment in(PaymentStatus status, String refundReference) {
        var refundedAt = status == PaymentStatus.REFUNDED ? EARLIER : null;
        return Payment.reconstitute(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), Money.of(6890, CurrencyCode.XOF),
            status, "STRIPE", "pi_1", refundReference, 0, EARLIER, refundedAt, EARLIER, EARLIER);
    }

    static Stream<Arguments> everyStatusAndOperation() {
        return Arrays.stream(PaymentStatus.values())
            .flatMap(status -> Arrays.stream(Operation.values()).map(operation -> Arguments.of(status, operation)));
    }

    @ParameterizedTest(name = "{1} from {0}")
    @MethodSource("everyStatusAndOperation")
    void everyOperationFollowsTheTransitionTable(PaymentStatus from, Operation operation) {
        var payment = in(from, null);

        if (operation.allowedFrom.contains(from)) {
            operation.apply.accept(payment, NOW);

            assertThat(payment.status()).isEqualTo(operation.changesStatus() ? operation.target : from);
            assertThat(payment.updatedAt()).isEqualTo(NOW);
            return;
        }
        assertThatThrownBy(() -> operation.apply.accept(payment, NOW))
            .isInstanceOf(DomainException.class)
            .hasMessage("payment cannot move from " + from + " to " + operation.target);
        assertThat(payment.status()).isEqualTo(from);
        assertThat(payment.updatedAt()).isEqualTo(EARLIER);
        assertThat(payment.capturedAt()).isEqualTo(EARLIER);
        assertThat(payment.refundedAt()).isEqualTo(from == PaymentStatus.REFUNDED ? EARLIER : null);
        assertThat(payment.refundReference()).isNull();
        assertThat(payment.refundAttempt()).isZero();
    }

    @Test
    void aNewPaymentIsPendingWithTheOrderAmount() {
        var payment = pending();

        assertThat(payment.status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(payment.amount()).isEqualTo(Money.of(6890, CurrencyCode.XOF));
        assertThat(payment.provider()).isEqualTo("STRIPE");
        assertThat(payment.providerReference()).isEqualTo("pi_1");
        assertThat(payment.refundReference()).isNull();
        assertThat(payment.refundAttempt()).isZero();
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
    void aSecondCaptureIsRefusedAndKeepsTheFirstCaptureTime() {
        var payment = pending();
        payment.capture(NOW);

        assertThatThrownBy(() -> payment.capture(NOW.plusSeconds(9))).isInstanceOf(DomainException.class);
        assertThat(payment.capturedAt()).isEqualTo(NOW);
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
    void aSecondRefundReferenceIsRefused() {
        var payment = in(PaymentStatus.REFUND_PENDING, "re_1");

        assertThatThrownBy(() -> payment.recordRefundReference("re_2", NOW)).isInstanceOf(DomainException.class);
        assertThat(payment.refundReference()).isEqualTo("re_1");
        assertThat(payment.updatedAt()).isEqualTo(EARLIER);
    }

    @Test
    void aRefundWithAProviderReferenceCannotBeReclaimed() {
        var payment = in(PaymentStatus.REFUND_PENDING, "re_1");

        assertThatThrownBy(() -> payment.reclaimRefund(NOW)).isInstanceOf(DomainException.class);
        assertThat(payment.updatedAt()).isEqualTo(EARLIER);
    }

    @Test
    void aProviderConfirmedFailureMakesTheRetryANewRefundAttempt() {
        var payment = in(PaymentStatus.REFUND_FAILED, "re_1");
        assertThat(payment.refundIdempotencyKey()).isEqualTo("refund-" + payment.id());

        payment.beginRefund(NOW);

        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        assertThat(payment.refundAttempt()).isEqualTo(1);
        assertThat(payment.refundReference()).isNull();
        assertThat(payment.refundIdempotencyKey()).isEqualTo("refund-" + payment.id() + "-1");
    }

    @Test
    void aFailureWithoutAProviderRefundRetriesWithTheSameKey() {
        var payment = pending();
        payment.capture(NOW);
        payment.beginRefund(NOW);
        payment.refundFailed(NOW.plusSeconds(1));

        payment.beginRefund(NOW.plusSeconds(2));

        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        assertThat(payment.refundAttempt()).isZero();
        assertThat(payment.refundIdempotencyKey()).isEqualTo("refund-" + payment.id());
    }

    @Test
    void aVerifiedFailureOverridesARecordedRefund() {
        var payment = in(PaymentStatus.REFUNDED, "re_1");

        payment.refundFailed(NOW);

        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUND_FAILED);
        assertThat(payment.refundedAt()).isNull();
        assertThat(payment.refundReference()).isEqualTo("re_1");
    }

    @Test
    void aVerifiedSuccessOverridesARecordedFailure() {
        var payment = in(PaymentStatus.REFUND_FAILED, null);

        payment.refundSucceeded(NOW);

        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(payment.refundedAt()).isEqualTo(NOW);
    }

    @Test
    void reconstituteRestoresEveryField() {
        var id = UUID.randomUUID();
        var order = UUID.randomUUID();
        var customer = UUID.randomUUID();
        var business = UUID.randomUUID();

        var payment = Payment.reconstitute(
            id, order, customer, business, Money.of(6890, CurrencyCode.XOF), PaymentStatus.REFUNDED, "STRIPE", "pi_9",
            "re_9", 2, NOW, NOW.plusSeconds(9), NOW.minusSeconds(5), NOW.plusSeconds(9));

        assertThat(payment.id()).isEqualTo(id);
        assertThat(payment.orderId()).isEqualTo(order);
        assertThat(payment.customerId()).isEqualTo(customer);
        assertThat(payment.businessId()).isEqualTo(business);
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(payment.refundReference()).isEqualTo("re_9");
        assertThat(payment.refundAttempt()).isEqualTo(2);
        assertThat(payment.refundIdempotencyKey()).isEqualTo("refund-" + id + "-2");
        assertThat(payment.capturedAt()).isEqualTo(NOW);
        assertThat(payment.refundedAt()).isEqualTo(NOW.plusSeconds(9));
        assertThat(payment.createdAt()).isEqualTo(NOW.minusSeconds(5));
        assertThat(payment.updatedAt()).isEqualTo(NOW.plusSeconds(9));
    }
}
