package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableOrderSystemRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;

@Service
public class TableTimeoutService {

    private final TableOrderSystemRepository system;
    private final VendorResponseWindow window;
    private final ApplicationEventPublisher events;
    private final TransactionTemplate transaction;
    private final Clock clock;

    public TableTimeoutService(
            TableOrderSystemRepository system, VendorResponseWindow window, ApplicationEventPublisher events,
            TransactionTemplate transaction, Clock clock) {
        this.system = system;
        this.window = window;
        this.events = events;
        this.transaction = transaction;
        this.clock = clock;
    }

    public int cancelUnanswered() {
        var now = clock.instant();
        var cancelled = system.expireUnanswered(now.minus(window.duration()), now);
        if (!cancelled.isEmpty()) {
            transaction.executeWithoutResult(status -> cancelled.stream()
                .flatMap(orderId -> system.find(orderId).stream())
                .forEach(order -> events.publishEvent(TableOrderUnanswered.of(order))));
        }
        return cancelled.size();
    }

    public int closeVisitsWithoutOrders() {
        var now = clock.instant();
        return system.closeVisitsWithoutOrders(now.minus(window.duration()), now);
    }
}
