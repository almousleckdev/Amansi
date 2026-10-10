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
public class OrderTipQuery {

    private final OrderRepository orders;

    public OrderTipQuery(OrderRepository orders) {
        this.orders = orders;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<TippableOrder> deliveredOrderOf(UUID customerId, UUID orderId) {
        return orders.findByIdAndCustomerId(orderId, customerId)
            .filter(order -> order.status() == OrderStatus.DELIVERED && order.deliveredAt() != null)
            .map(order -> new TippableOrder(
                order.id(), order.customerId(), order.businessId(), order.businessDisplayName(), order.reference(),
                order.deliveredAt()));
    }
}
