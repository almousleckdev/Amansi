package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.ProviderPaymentStateStatus;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.paymentscommission.domain.ProviderPaymentState;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.UUID;

@Service
public class PaymentSettlement {

    private final PaymentProvider provider;
    private final PaymentSystemRepository payments;
    private final PaymentCapture capture;
    private final TransactionTemplate transaction;
    private final Clock clock;

    PaymentSettlement(
            PaymentProvider provider, PaymentSystemRepository payments, PaymentCapture capture,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, Clock clock) {
        this.provider = provider;
        this.payments = payments;
        this.capture = capture;
        this.transaction = transaction;
        this.clock = clock;
    }

    public Payment settle(UUID paymentId) {
        return transaction.execute(status -> settleLocked(paymentId));
    }

    private Payment settleLocked(UUID paymentId) {
        var payment = payments.findByIdForUpdate(paymentId)
            .orElseThrow(() -> new ResourceNotFoundException("payment not found"));
        if (payment.status() != PaymentStatus.PENDING && payment.status() != PaymentStatus.FAILED) {
            return payment;
        }
        var state = provider.retrieve(payment.providerReference());
        var now = clock.instant();
        if (state.status() == ProviderPaymentStateStatus.SUCCEEDED) {
            capture.capture(payment, state.amountMinorUnits(), state.currency(), now);
        } else if (state.status() == ProviderPaymentStateStatus.CANCELLED && payment.status() == PaymentStatus.PENDING) {
            payment.fail(now);
            payments.save(payment);
        }
        return payment;
    }
}
