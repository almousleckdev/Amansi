package com.amansi.chat.infrastructure;

import com.amansi.cartordering.application.OrderChatQuery;
import com.amansi.cartordering.application.OrderChatView;
import com.amansi.chat.domain.OrderChatContext;
import com.amansi.chat.domain.OrderChatContextProvider;
import com.amansi.deliverydispatch.application.DeliveryChatQuery;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Component
class OrderChatContextAdapter implements OrderChatContextProvider {

    private final OrderChatQuery orders;
    private final DeliveryChatQuery deliveries;

    OrderChatContextAdapter(OrderChatQuery orders, DeliveryChatQuery deliveries) {
        this.orders = orders;
        this.deliveries = deliveries;
    }

    @Override
    public Optional<OrderChatContext> of(UUID orderId) {
        return orders.find(orderId).map(this::contextOf);
    }

    @Override
    public Optional<OrderChatContext> activeBetween(UUID customerId, UUID businessId) {
        return orders.activeOfCustomer(customerId).stream()
            .filter(order -> order.businessId().equals(businessId) && order.paid())
            .findFirst().map(this::contextOf);
    }

    @Override
    public List<OrderChatContext> activeOfCustomer(UUID customerId) {
        return orders.activeOfCustomer(customerId).stream().map(this::contextOf).toList();
    }

    @Override
    public List<OrderChatContext> activeOfBusiness(UUID businessId) {
        return orders.activeOfBusiness(businessId).stream().map(this::contextOf).toList();
    }

    @Override
    public Optional<OrderChatContext> activeOfRider(UUID riderId) {
        return deliveries.activeOrderOf(riderId).flatMap(this::of);
    }

    private OrderChatContext contextOf(OrderChatView order) {
        return new OrderChatContext(
            order.orderId(), order.reference(), order.customerId(), order.businessId(), order.businessName(),
            order.paid(), order.ended(), deliveries.assignedRiderOf(order.orderId()).orElse(null),
            deliveries.hasBeenPickedUp(order.orderId()));
    }
}
