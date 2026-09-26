package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderPaymentQuery;
import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Consumer;
import java.util.stream.Collectors;

@Service
public class PaymentReconciler {

    private static final Logger LOGGER = LoggerFactory.getLogger(PaymentReconciler.class);
    private static final int BATCH_SIZE = 100;
    private static final Duration STUCK_REFUND_AGE = Duration.ofMinutes(1);

    private final PaymentSystemRepository payments;
    private final OrderPaymentQuery orderPaymentQuery;
    private final PaymentProvider provider;
    private final RefundService refundService;
    private final TransactionTemplate transaction;
    private final Clock clock;

    public PaymentReconciler(
            PaymentSystemRepository payments, OrderPaymentQuery orderPaymentQuery, PaymentProvider provider,
            RefundService refundService, @Qualifier("adminTransactionTemplate") TransactionTemplate transaction,
            Clock clock) {
        this.payments = payments;
        this.orderPaymentQuery = orderPaymentQuery;
        this.provider = provider;
        this.refundService = refundService;
        this.transaction = transaction;
        this.clock = clock;
    }

    public void runOnce() {
        withCancelledOrders(payments.findByStatus(PaymentStatus.PENDING, BATCH_SIZE)).forEach(
            payment -> isolated(payment, this::cancelAtProvider));
        withCancelledOrders(payments.findByStatus(PaymentStatus.CAPTURED, BATCH_SIZE)).forEach(
            payment -> isolated(payment, captured -> refundService.refund(captured.id())));
        payments.findStuckRefunds(clock.instant().minus(STUCK_REFUND_AGE), BATCH_SIZE).forEach(
            payment -> isolated(payment, stuck -> refundService.refund(stuck.id())));
    }

    private List<Payment> withCancelledOrders(List<Payment> candidates) {
        if (candidates.isEmpty()) {
            return List.of();
        }
        Set<UUID> orderIds = candidates.stream().map(Payment::orderId).collect(Collectors.toSet());
        var cancelled = orderPaymentQuery.cancelledAmong(orderIds);
        return candidates.stream().filter(payment -> cancelled.contains(payment.orderId())).toList();
    }

    private void cancelAtProvider(Payment payment) {
        if (provider.cancelPayment(payment.providerReference()) != CancelResult.CANCELLED) {
            return;
        }
        transaction.executeWithoutResult(status -> payments.findByIdForUpdate(payment.id())
            .filter(locked -> locked.status() == PaymentStatus.PENDING)
            .ifPresent(locked -> {
                locked.fail(clock.instant());
                payments.save(locked);
            }));
    }

    private void isolated(Payment payment, Consumer<Payment> action) {
        try {
            action.accept(payment);
        } catch (RuntimeException failure) {
            LOGGER.warn("payment reconciliation failed for {}: {}", payment.id(), failure.getClass().getSimpleName());
        }
    }
}
