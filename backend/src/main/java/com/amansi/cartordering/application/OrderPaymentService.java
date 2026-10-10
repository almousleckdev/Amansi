package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.promotions.application.PromotionUsageService;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


import java.time.Clock;
import java.util.UUID;

@NamedInterface
@Service
public class OrderPaymentService {

    private final OrderSystemRepository system;
    private final ApplicationEventPublisher events;
    private final PromotionUsageService usage;
    private final Clock clock;

    public OrderPaymentService(
            OrderSystemRepository system, ApplicationEventPublisher events, PromotionUsageService usage, Clock clock) {
        this.system = system;
        this.usage = usage;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public MarkPaidResult markPaid(UUID orderId) {
        if (system.markPaid(orderId, clock.instant())) {
            usage.consume(orderId);
            system.identityOf(orderId).ifPresent(order -> events.publishEvent(new OrderPaid(order.customerId(), order.businessId(), orderId, order.reference())));
            return MarkPaidResult.PLACED;
        }
        return system.statusOf(orderId)
            .filter(status -> status == OrderStatus.PLACED)
            .map(status -> MarkPaidResult.ALREADY_PLACED)
            .orElse(MarkPaidResult.NOT_PAYABLE);
    }
}
