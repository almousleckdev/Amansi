package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class OrderPartiesQuery {

    private final OrderSystemRepository system;

    OrderPartiesQuery(OrderSystemRepository system) {
        this.system = system;
    }

    public Optional<OrderParties> find(UUID orderId) {
        return system.identityOf(orderId)
            .map(order -> new OrderParties(order.businessId(), order.customerId(), order.reference()));
    }
}
