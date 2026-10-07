package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.customeridentity.application.CustomerScoped;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class ReviewableOrderQuery {

    private final OrderRepository orders;

    public ReviewableOrderQuery(OrderRepository orders) {
        this.orders = orders;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<ReviewableOrder> deliveredOrderOf(UUID customerId, UUID orderId) {
        return orders.findByIdAndCustomerId(orderId, customerId)
            .filter(order -> order.status() == OrderStatus.DELIVERED)
            .map(order -> new ReviewableOrder(order.id(), order.businessId(), order.locationId()));
    }
}
