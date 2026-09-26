package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.paymentscommission.domain.ProviderRefund;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.UUID;

@Service
public class RefundService {

    private final PaymentProvider provider;
    private final PaymentSystemRepository payments;
    private final TransactionTemplate transaction;
    private final Clock clock;

    public RefundService(
            PaymentProvider provider, PaymentSystemRepository payments,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, Clock clock) {
        this.provider = provider;
        this.payments = payments;
        this.transaction = transaction;
        this.clock = clock;
    }

    public void refund(UUID paymentId) {
        var claim = transaction.execute(status -> claim(paymentId));
        if (claim == null) {
            return;
        }
        ProviderRefund refund;
        try {
            refund = provider.refund(claim.reference(), claim.amount(), "refund-" + paymentId);
        } catch (ProviderUnavailableException unavailable) {
            transaction.executeWithoutResult(status -> markFailed(paymentId));
            return;
        }
        transaction.executeWithoutResult(status -> record(paymentId, refund));
    }

    private @Nullable Claim claim(UUID paymentId) {
        var found = payments.findByIdForUpdate(paymentId);
        if (found.isEmpty()) {
            return null;
        }
        var payment = found.get();
        if (payment.status() == PaymentStatus.CAPTURED || payment.status() == PaymentStatus.REFUND_FAILED) {
            payment.beginRefund(clock.instant());
            payments.save(payment);
            return new Claim(payment.providerReference(), payment.amount());
        }
        if (payment.status() == PaymentStatus.REFUND_PENDING && payment.refundReference() == null) {
            return new Claim(payment.providerReference(), payment.amount());
        }
        return null;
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
        payments.findByIdForUpdate(paymentId)
            .filter(payment -> payment.status() == PaymentStatus.REFUND_PENDING)
            .ifPresent(payment -> complete(payment, refund));
    }

    private void complete(Payment payment, ProviderRefund refund) {
        var now = clock.instant();
        payment.recordRefundReference(refund.reference(), now);
        if (refund.succeeded()) {
            payment.refundSucceeded(now);
        }
        payments.save(payment);
    }

    private record Claim(String reference, Money amount) {
    }
}
