package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@NamedInterface
@Service
public class OrderDeliveryService {

    private final OrderSystemRepository system;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public OrderDeliveryService(OrderSystemRepository system, ApplicationEventPublisher events, Clock clock) {
        this.system = system;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public boolean markDelivered(UUID orderId) {
        if (!system.markDelivered(orderId, clock.instant())) {
            return false;
        }
        system.identityOf(orderId).ifPresent(order -> {
            events.publishEvent(new OrderStatusChanged(
                order.customerId(), orderId, order.reference(), order.businessName(), OrderStatus.DELIVERED, null));
            events.publishEvent(new OrderReachedCustomer(order.businessId(), orderId, order.reference()));
        });
        events.publishEvent(new OrderProgressed(orderId));
        return true;
    }
}
