package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBillPaymentSystemRepository;
import com.amansi.cartordering.domain.TableOrderSystemRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;

@Service
public class TableTimeoutService {

    private final TableOrderSystemRepository system;
    private final TableBillPaymentSystemRepository payments;
    private final TableOrderWindows windows;
    private final ApplicationEventPublisher events;
    private final TransactionTemplate transaction;
    private final Clock clock;

    public TableTimeoutService(
            TableOrderSystemRepository system, TableBillPaymentSystemRepository payments, TableOrderWindows windows,
            ApplicationEventPublisher events, TransactionTemplate transaction, Clock clock) {
        this.system = system;
        this.payments = payments;
        this.windows = windows;
        this.events = events;
        this.transaction = transaction;
        this.clock = clock;
    }

    public int cancelUnanswered() {
        var now = clock.instant();
        var cancelled = system.expireUnanswered(now.minus(windows.answer()), now);
        if (!cancelled.isEmpty()) {
            transaction.executeWithoutResult(status -> cancelled.stream()
                .flatMap(orderId -> system.find(orderId).stream())
                .forEach(order -> events.publishEvent(TableOrderUnanswered.of(order))));
        }
        return cancelled.size();
    }

    public int closeAbandonedPayments() {
        var now = clock.instant();
        return payments.cancelStartedBefore(now.minus(windows.payment()), now);
    }

    public int closeVisitsWithoutOrders() {
        var now = clock.instant();
        return system.closeVisitsWithoutOrders(now.minus(windows.answer()), now);
    }
}
