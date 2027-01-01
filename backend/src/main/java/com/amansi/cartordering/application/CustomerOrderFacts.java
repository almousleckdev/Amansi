package com.amansi.cartordering.application;

import java.util.Set;
import com.amansi.cartordering.domain.CustomerOrderFactsReader;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class CustomerOrderFacts {

    private final CustomerOrderFactsReader reader;

    public CustomerOrderFacts(CustomerOrderFactsReader reader) {
        this.reader = reader;
    }

    @Transactional(readOnly = true)
    public boolean hasOrdered(UUID customerId) {
        return reader.hasAnyOrder(customerId);
    }

    @Transactional(readOnly = true)
    public boolean hasReceivedAnOrder(UUID customerId) {
        return reader.hasDeliveredOrder(customerId);
    }

    @Transactional(readOnly = true)
    public boolean hasPaidOrderInProgress(UUID customerId) {
        return reader.hasPaidOrderInProgress(customerId);
    }

    @Transactional(readOnly = true)
    public Set<UUID> restaurantsOrderedFrom(UUID customerId) {
        return reader.businessesDeliveredFrom(customerId);
    }

    @Transactional(readOnly = true)
    public Optional<DeliveredOrder> firstDeliveredOrder(UUID customerId, long minimumFoodSubtotalMinorUnits) {
        return reader.earliestDelivered(customerId, minimumFoodSubtotalMinorUnits)
            .map(fact -> new DeliveredOrder(fact.orderId(), fact.foodSubtotalMinorUnits(), fact.deliveredAt()));
    }
}
