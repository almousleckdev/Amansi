package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderPaymentQuery;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.Locale;
import java.util.UUID;

@Service
public class PaymentService {

    private final OrderPaymentQuery orderPaymentQuery;
    private final PaymentTransactions transactions;
    private final PaymentProvider provider;
    private final PaymentSettlement settlement;
    private final Clock clock;
    private final String providerName;

    public PaymentService(
            OrderPaymentQuery orderPaymentQuery, PaymentTransactions transactions, PaymentProvider provider,
            PaymentSettlement settlement, Clock clock,
            @Value("${amansi.payments.provider:stripe}") String providerName) {
        this.orderPaymentQuery = orderPaymentQuery;
        this.transactions = transactions;
        this.provider = provider;
        this.settlement = settlement;
        this.clock = clock;
        this.providerName = providerName.toUpperCase(Locale.ROOT);
    }

    public StartedPayment startPayment(UUID customerId, UUID orderId) {
        var order = orderPaymentQuery.findPayable(customerId, orderId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        if (!order.payable()) {
            throw new ConflictException("this order cannot be paid");
        }
        if (!order.restaurantOpen()) {
            throw new ConflictException("the restaurant is closed now, so this order cannot be paid");
        }
        var existing = transactions.find(customerId, orderId);
        if (existing.isPresent()) {
            return started(existing.get());
        }
        var created = provider.createPayment(order.total(), orderId, "payment-" + orderId);
        var payment = Payment.create(
            orderId, order.customerId(), order.businessId(), order.total(), providerName, created.reference(),
            clock.instant());
        var winner = transactions.insertOrFindExisting(payment)
            .orElseThrow(() -> new ConflictException("the payment changed while it was being started, please try again"));
        if (winner.providerReference().equals(created.reference())) {
            return new StartedPayment(winner.id(), winner.status(), winner.amount(), created.clientSecret());
        }
        return started(winner);
    }

    public Payment get(UUID customerId, UUID orderId) {
        return transactions.find(customerId, orderId)
            .orElseThrow(() -> new ResourceNotFoundException("payment not found"));
    }

    public Payment confirm(UUID customerId, UUID orderId) {
        var payment = get(customerId, orderId);
        return settlement.settle(payment.id());
    }

    private StartedPayment started(Payment payment) {
        return new StartedPayment(
            payment.id(), payment.status(), payment.amount(), provider.clientSecretOf(payment.providerReference()));
    }
}
