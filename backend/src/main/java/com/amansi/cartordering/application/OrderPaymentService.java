package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@NamedInterface
@Service
public class OrderPaymentService {

    private final OrderSystemRepository system;
    private final Clock clock;

    public OrderPaymentService(OrderSystemRepository system, Clock clock) {
        this.system = system;
        this.clock = clock;
    }

    public MarkPaidResult markPaid(UUID orderId) {
        if (system.markPaid(orderId, clock.instant())) {
            return MarkPaidResult.PLACED;
        }
        return system.statusOf(orderId)
            .filter(status -> status == OrderStatus.PLACED)
            .map(status -> MarkPaidResult.ALREADY_PLACED)
            .orElse(MarkPaidResult.NOT_PAYABLE);
    }
}
