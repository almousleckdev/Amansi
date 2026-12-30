package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.promotions.application.PromotionUsageService;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.UUID;

@Service
public class VendorResponseTimeoutService {

    private final OrderSystemRepository system;
    private final PromotionUsageService usage;
    private final VendorResponseWindow window;
    private final ApplicationEventPublisher events;
    private final TransactionTemplate transaction;
    private final Clock clock;

    public VendorResponseTimeoutService(
            OrderSystemRepository system, PromotionUsageService usage, VendorResponseWindow window,
            ApplicationEventPublisher events, TransactionTemplate transaction, Clock clock) {
        this.system = system;
        this.usage = usage;
        this.window = window;
        this.events = events;
        this.transaction = transaction;
        this.clock = clock;
    }

    public int cancelUnanswered() {
        var now = clock.instant();
        var cancelled = system.expireUnansweredPaid(now.minus(window.duration()), now);
        cancelled.forEach(usage::release);
        if (!cancelled.isEmpty()) {
            transaction.executeWithoutResult(status -> cancelled.forEach(this::announce));
        }
        return cancelled.size();
    }

    private void announce(UUID orderId) {
        system.identityOf(orderId).ifPresent(order -> events.publishEvent(new OrderUnanswered(
            order.businessId(), order.customerId(), orderId, order.reference(), order.businessName())));
        events.publishEvent(new OrderProgressed(orderId));
    }
}
