package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;

@Component
class PaymentCancellation {

    private final PaymentProvider provider;
    private final PaymentSystemRepository payments;
    private final TransactionTemplate transaction;
    private final Clock clock;

    PaymentCancellation(
            PaymentProvider provider, PaymentSystemRepository payments,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, Clock clock) {
        this.provider = provider;
        this.payments = payments;
        this.transaction = transaction;
        this.clock = clock;
    }

    CancelResult cancel(Payment payment) {
        var result = provider.cancelPayment(payment.providerReference());
        if (result == CancelResult.CANCELLED) {
            transaction.executeWithoutResult(status -> payments.findByIdForUpdate(payment.id())
                .filter(locked -> locked.status() == PaymentStatus.PENDING)
                .ifPresent(locked -> {
                    locked.fail(clock.instant());
                    payments.save(locked);
                }));
        }
        return result;
    }
}
