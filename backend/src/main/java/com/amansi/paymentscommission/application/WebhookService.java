package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderPaymentService;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentEvent;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.paymentscommission.domain.WebhookEventRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;

@Service
public class WebhookService {

    private static final String OUTCOME_APPLIED = "APPLIED";
    private static final String OUTCOME_IGNORED = "IGNORED";
    private static final String OUTCOME_REJECTED = "REJECTED";

    private final PaymentProvider provider;
    private final PaymentSystemRepository payments;
    private final WebhookEventRepository events;
    private final OrderPaymentService orderPaymentService;
    private final TransactionTemplate transaction;
    private final Clock clock;

    public WebhookService(
            PaymentProvider provider, PaymentSystemRepository payments, WebhookEventRepository events,
            OrderPaymentService orderPaymentService,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, Clock clock) {
        this.provider = provider;
        this.payments = payments;
        this.events = events;
        this.orderPaymentService = orderPaymentService;
        this.transaction = transaction;
        this.clock = clock;
    }

    public void handle(byte[] rawBody, String signatureHeader) {
        var event = provider.parseWebhook(rawBody, signatureHeader);
        transaction.executeWithoutResult(status -> apply(event));
    }

    private void apply(PaymentEvent event) {
        var now = clock.instant();
        if (!events.recordIfNew(event.providerEventId(), event.type().name(), now)) {
            return;
        }
        var reference = event.paymentReference();
        if (event.type() == PaymentEventType.IGNORED || reference == null || reference.isBlank()) {
            events.recordOutcome(event.providerEventId(), null, OUTCOME_IGNORED);
            return;
        }
        var found = payments.findByProviderReferenceForUpdate(reference);
        if (found.isEmpty()) {
            events.recordOutcome(event.providerEventId(), null, OUTCOME_IGNORED);
            return;
        }
        var payment = found.get();
        var outcome = switch (event.type()) {
            case PAYMENT_SUCCEEDED -> capture(payment, event, now);
            case PAYMENT_FAILED -> OUTCOME_APPLIED;
            case PAYMENT_CANCELLED -> failIfPending(payment, now);
            case REFUND_SUCCEEDED -> completeRefund(payment, now);
            case REFUND_FAILED -> failRefund(payment, now);
            case IGNORED -> OUTCOME_IGNORED;
        };
        events.recordOutcome(event.providerEventId(), payment.id(), outcome);
    }

    private String capture(Payment payment, PaymentEvent event, Instant now) {
        if (!matchesAmount(payment, event)) {
            return OUTCOME_REJECTED;
        }
        if (payment.status() != PaymentStatus.PENDING && payment.status() != PaymentStatus.FAILED) {
            return OUTCOME_IGNORED;
        }
        payment.capture(now);
        payments.save(payment);
        orderPaymentService.markPaid(payment.orderId());
        return OUTCOME_APPLIED;
    }

    private boolean matchesAmount(Payment payment, PaymentEvent event) {
        return payment.amount().amountMinorUnits() == event.amountMinorUnits()
            && event.currency() != null
            && payment.amount().currency().name().equalsIgnoreCase(event.currency());
    }

    private String failIfPending(Payment payment, Instant now) {
        if (payment.status() != PaymentStatus.PENDING) {
            return OUTCOME_IGNORED;
        }
        payment.fail(now);
        payments.save(payment);
        return OUTCOME_APPLIED;
    }

    private String completeRefund(Payment payment, Instant now) {
        if (payment.status() != PaymentStatus.REFUND_PENDING) {
            return OUTCOME_IGNORED;
        }
        payment.refundSucceeded(now);
        payments.save(payment);
        return OUTCOME_APPLIED;
    }

    private String failRefund(Payment payment, Instant now) {
        if (payment.status() != PaymentStatus.REFUND_PENDING) {
            return OUTCOME_IGNORED;
        }
        payment.refundFailed(now);
        payments.save(payment);
        return OUTCOME_APPLIED;
    }
}
