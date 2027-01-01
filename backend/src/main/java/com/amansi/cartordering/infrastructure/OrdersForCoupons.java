package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.CustomerOrderFactsReader;
import com.amansi.promotions.application.CustomerOrderHistory;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Component
class OrdersForCoupons implements CustomerOrderHistory {

    private final CustomerOrderFactsReader orders;

    OrdersForCoupons(CustomerOrderFactsReader orders) {
        this.orders = orders;
    }

    @Override
    public boolean hasPaidOrderInProgress(UUID customerId) {
        return orders.hasPaidOrderInProgress(customerId);
    }

    @Override
    public Optional<Instant> lastDeliveredAt(UUID customerId) {
        return orders.lastDeliveredAt(customerId);
    }
}
