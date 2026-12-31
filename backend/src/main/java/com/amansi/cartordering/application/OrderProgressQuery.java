package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class OrderProgressQuery {

    private final OrderSystemRepository system;

    OrderProgressQuery(OrderSystemRepository system) {
        this.system = system;
    }

    public Optional<OrderProgressView> find(UUID orderId) {
        return system.identityOf(orderId).flatMap(order -> system.statusOf(orderId)
            .map(status -> new OrderProgressView(
                order.customerId(), order.businessName(), phaseOf(status), system.estimatedReadyAt(orderId).orElse(null))));
    }

    private static OrderProgressPhase phaseOf(OrderStatus status) {
        return switch (status) {
            case PENDING_PAYMENT, PLACED -> OrderProgressPhase.NOT_STARTED;
            case ACCEPTED, PREPARING -> OrderProgressPhase.COOKING;
            case READY_FOR_PICKUP -> OrderProgressPhase.READY;
            case DELIVERED, REJECTED, CANCELLED -> OrderProgressPhase.CLOSED;
        };
    }
}
