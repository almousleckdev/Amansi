package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@NamedInterface
@Service
public class OrderDeliveryService {

    private final OrderSystemRepository system;
    private final Clock clock;

    public OrderDeliveryService(OrderSystemRepository system, Clock clock) {
        this.system = system;
        this.clock = clock;
    }

    public boolean markDelivered(UUID orderId) {
        return system.markDelivered(orderId, clock.instant());
    }
}
