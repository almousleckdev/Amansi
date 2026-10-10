package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentEvent;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.paymentscommission.domain.Tip;
import com.amansi.paymentscommission.domain.TipStatus;
import com.amansi.paymentscommission.domain.TipSystemRepository;
import com.amansi.paymentscommission.domain.WebhookEventRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;

@Service
public class WebhookService {

    private static final String OUTCOME_APPLIED = PaymentCapture.APPLIED;
    private static final String OUTCOME_IGNORED = PaymentCapture.IGNORED;

    private final PaymentProvider provider;
    private final PaymentSystemRepository payments;
    private final WebhookEventRepository events;
    private final PaymentCapture capture;
    private final TipSystemRepository tips;
    private final TipCapture tipCapture;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher eventPublisher;
    private final Clock clock;

    public WebhookService(
            PaymentProvider provider, PaymentSystemRepository payments, WebhookEventRepository events,
            PaymentCapture capture, TipSystemRepository tips, TipCapture tipCapture,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher eventPublisher,
            Clock clock) {
        this.provider = provider;
        this.payments = payments;
        this.events = events;
        this.capture = capture;
        this.tips = tips;
        this.tipCapture = tipCapture;
        this.transaction = transaction;
        this.eventPublisher = eventPublisher;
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
            applyToTip(event, reference, now);
            return;
        }
        var payment = found.get();
        var outcome = switch (event.type()) {
            case PAYMENT_SUCCEEDED -> capture.capture(payment, event.amountMinorUnits(), event.currency(), now);
            case PAYMENT_FAILED -> OUTCOME_APPLIED;
            case PAYMENT_CANCELLED -> failIfPending(payment, now);
            case REFUND_SUCCEEDED -> completeRefund(payment, event, now);
            case REFUND_FAILED -> failRefund(payment, event, now);
            case IGNORED -> OUTCOME_IGNORED;
        };
        events.recordOutcome(event.providerEventId(), payment.id(), outcome);
    }

    private void applyToTip(PaymentEvent event, String reference, Instant now) {
        var tip = tips.findByProviderReferenceForUpdate(reference);
        if (tip.isEmpty()) {
            events.recordOutcome(event.providerEventId(), null, OUTCOME_IGNORED);
            return;
        }
        var outcome = switch (event.type()) {
            case PAYMENT_SUCCEEDED -> tipCapture.capture(tip.get(), event.amountMinorUnits(), event.currency(), now);
            case PAYMENT_CANCELLED -> failTipIfPending(tip.get(), now);
            default -> OUTCOME_IGNORED;
        };
        events.recordOutcome(event.providerEventId(), tip.get().id(), outcome);
    }

    private String failTipIfPending(Tip tip, Instant now) {
        if (tip.status() != TipStatus.PENDING) {
            return OUTCOME_IGNORED;
        }
        tip.fail(now);
        tips.save(tip);
        return OUTCOME_APPLIED;
    }

    private String failIfPending(Payment payment, Instant now) {
        if (payment.status() != PaymentStatus.PENDING) {
            return OUTCOME_IGNORED;
        }
        payment.fail(now);
        payments.save(payment);
        return OUTCOME_APPLIED;
    }

    private String completeRefund(Payment payment, PaymentEvent event, Instant now) {
        if (payment.status() != PaymentStatus.REFUND_PENDING && payment.status() != PaymentStatus.REFUND_FAILED) {
            return OUTCOME_IGNORED;
        }
        if (!matchOrAdoptRefund(payment, event, now)) {
            return OUTCOME_IGNORED;
        }
        payment.refundSucceeded(now);
        payments.save(payment);
        eventPublisher.publishEvent(new PaymentRefunded(payment.customerId(), payment.orderId(), payment.amount()));
        return OUTCOME_APPLIED;
    }

    private String failRefund(Payment payment, PaymentEvent event, Instant now) {
        if (payment.status() == PaymentStatus.REFUND_FAILED && payment.refundReference() == null) {
            return confirmUnconfirmedFailure(payment, event, now);
        }
        if (payment.status() != PaymentStatus.REFUND_PENDING && payment.status() != PaymentStatus.REFUNDED) {
            return OUTCOME_IGNORED;
        }
        if (!matchOrAdoptRefund(payment, event, now)) {
            return OUTCOME_IGNORED;
        }
        payment.refundFailed(now);
        payments.save(payment);
        return OUTCOME_APPLIED;
    }

    private String confirmUnconfirmedFailure(Payment payment, PaymentEvent event, Instant now) {
        if (!matchOrAdoptRefund(payment, event, now)) {
            return OUTCOME_IGNORED;
        }
        payments.save(payment);
        return OUTCOME_APPLIED;
    }

    private boolean matchOrAdoptRefund(Payment payment, PaymentEvent event, Instant now) {
        var eventRefund = event.refundReference();
        if (eventRefund == null || eventRefund.isBlank()) {
            return false;
        }
        var recorded = payment.refundReference();
        if (recorded == null) {
            payment.recordRefundReference(eventRefund, now);
            return true;
        }
        return recorded.equals(eventRefund);
    }
}
