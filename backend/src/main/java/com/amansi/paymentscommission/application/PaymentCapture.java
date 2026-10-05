package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderPaymentService;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import org.springframework.stereotype.Component;

import java.time.Instant;

@Component
class PaymentCapture {

    static final String APPLIED = "APPLIED";
    static final String IGNORED = "IGNORED";
    static final String REJECTED = "REJECTED";

    private final PaymentSystemRepository payments;
    private final OrderPaymentService orderPaymentService;

    PaymentCapture(PaymentSystemRepository payments, OrderPaymentService orderPaymentService) {
        this.payments = payments;
        this.orderPaymentService = orderPaymentService;
    }

    String capture(Payment payment, long amountMinorUnits, String currency, Instant now) {
        if (!matchesAmount(payment, amountMinorUnits, currency)) {
            return REJECTED;
        }
        if (payment.status() != PaymentStatus.PENDING && payment.status() != PaymentStatus.FAILED) {
            return IGNORED;
        }
        payment.capture(now);
        payments.save(payment);
        orderPaymentService.markPaid(payment.orderId());
        return APPLIED;
    }

    private static boolean matchesAmount(Payment payment, long amountMinorUnits, String currency) {
        return payment.amount().amountMinorUnits() == amountMinorUnits
            && currency != null
            && payment.amount().currency().name().equalsIgnoreCase(currency);
    }
}
