package com.amansi.paymentscommission.application;

import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@Service
public class PaymentTransactions {

    private final PaymentRepository payments;

    public PaymentTransactions(PaymentRepository payments) {
        this.payments = payments;
    }

    @Transactional
    @CustomerScoped
    public Optional<Payment> insertOrFindExisting(Payment payment) {
        if (payments.insert(payment)) {
            return Optional.of(payment);
        }
        return payments.findByOrderIdAndCustomerId(payment.orderId(), payment.customerId());
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Optional<Payment> find(UUID customerId, UUID orderId) {
        return payments.findByOrderIdAndCustomerId(orderId, customerId);
    }
}
