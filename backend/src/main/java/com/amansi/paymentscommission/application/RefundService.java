package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.paymentscommission.domain.ProviderRefund;
import com.amansi.platform.api.ProviderUnavailableException;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;

@Service
public class RefundService {

    static final Duration STUCK_REFUND_AGE = Duration.ofMinutes(1);

    private static final Set<PaymentStatus> REFERENCE_RECORDABLE =
        Set.of(PaymentStatus.REFUND_PENDING, PaymentStatus.REFUNDED, PaymentStatus.REFUND_FAILED);

    private final PaymentProvider provider;
    private final PaymentSystemRepository payments;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public RefundService(
            PaymentProvider provider, PaymentSystemRepository payments,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher events,
            Clock clock) {
        this.provider = provider;
        this.payments = payments;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void refund(UUID paymentId) {
        start(paymentId, false);
    }

    public RefundStart retryFailedRefund(UUID paymentId) {
        return start(paymentId, true);
    }

    private RefundStart start(UUID paymentId, boolean onlyFailed) {
        var claim = Objects.requireNonNull(transaction.execute(status -> claim(paymentId, onlyFailed)));
        var request = claim.request();
        if (request == null) {
            return claim.outcome();
        }
        ProviderRefund refund;
        try {
            refund = provider.refund(request.providerReference(), request.amount(), request.idempotencyKey());
        } catch (ProviderUnavailableException unavailable) {
            transaction.executeWithoutResult(status -> markFailed(paymentId));
            return RefundStart.STARTED;
        }
        transaction.executeWithoutResult(status -> record(paymentId, refund));
        return RefundStart.STARTED;
    }

    private RefundServiceClaim claim(UUID paymentId, boolean onlyFailed) {
        var found = payments.findByIdForUpdate(paymentId);
        if (found.isEmpty()) {
            return new RefundServiceClaim(RefundStart.NOT_FOUND, null);
        }
        var payment = found.get();
        var now = clock.instant();
        if (payment.status() == PaymentStatus.REFUND_FAILED
                || (!onlyFailed && payment.status() == PaymentStatus.CAPTURED)) {
            payment.beginRefund(now);
        } else if (!onlyFailed && isStuck(payment, now)) {
            payment.reclaimRefund(now);
        } else {
            return new RefundServiceClaim(RefundStart.NOT_CLAIMED, null);
        }
        payments.save(payment);
        return new RefundServiceClaim(RefundStart.STARTED,
            new RefundRequest(payment.providerReference(), payment.amount(), payment.refundIdempotencyKey()));
    }

    private boolean isStuck(Payment payment, Instant now) {
        return payment.status() == PaymentStatus.REFUND_PENDING
            && payment.refundReference() == null
            && payment.updatedAt().isBefore(now.minus(STUCK_REFUND_AGE));
    }

    private void markFailed(UUID paymentId) {
        payments.findByIdForUpdate(paymentId)
            .filter(payment -> payment.status() == PaymentStatus.REFUND_PENDING)
            .ifPresent(payment -> {
                payment.refundFailed(clock.instant());
                payments.save(payment);
            });
    }

    private void record(UUID paymentId, ProviderRefund refund) {
        payments.findByIdForUpdate(paymentId).ifPresent(payment -> complete(payment, refund));
    }

    private void complete(Payment payment, ProviderRefund refund) {
        var now = clock.instant();
        var changed = false;
        if (payment.refundReference() == null && REFERENCE_RECORDABLE.contains(payment.status())) {
            payment.recordRefundReference(refund.reference(), now);
            changed = true;
        }
        if (refund.succeeded() && payment.status() == PaymentStatus.REFUND_PENDING
                && refund.reference().equals(payment.refundReference())) {
            payment.refundSucceeded(now);
            events.publishEvent(new PaymentRefunded(payment.customerId(), payment.orderId(), payment.amount()));
            changed = true;
        }
        if (changed) {
            payments.save(payment);
        }
    }

}
