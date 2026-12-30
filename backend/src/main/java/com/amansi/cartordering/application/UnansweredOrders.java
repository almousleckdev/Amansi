package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@NamedInterface
@Service
public class UnansweredOrders {

    private final OrderSystemRepository system;
    private final VendorResponseWindow window;
    private final Clock clock;

    public UnansweredOrders(OrderSystemRepository system, VendorResponseWindow window, Clock clock) {
        this.system = system;
        this.window = window;
        this.clock = clock;
    }

    public Map<UUID, Instant> answerDeadlinesOf(Set<UUID> orderIds) {
        var now = clock.instant();
        return system.paymentTimesOfUnanswered(orderIds).entrySet().stream()
            .map(paid -> Map.entry(paid.getKey(), paid.getValue().plus(window.duration())))
            .filter(deadline -> deadline.getValue().isAfter(now))
            .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
    }
}
