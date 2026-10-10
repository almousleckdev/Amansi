package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderChatReader;
import com.amansi.cartordering.domain.OrderChatSnapshot;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class OrderChatQuery {

    private final OrderChatReader reader;

    public OrderChatQuery(OrderChatReader reader) {
        this.reader = reader;
    }

    @Transactional(readOnly = true)
    public Optional<OrderChatView> find(UUID orderId) {
        return reader.find(orderId).map(OrderChatQuery::viewOf);
    }

    @Transactional(readOnly = true)
    public List<OrderChatView> activeOfCustomer(UUID customerId) {
        return reader.activeOfCustomer(customerId).stream().map(OrderChatQuery::viewOf).toList();
    }

    @Transactional(readOnly = true)
    public List<OrderChatView> activeOfBusiness(UUID businessId) {
        return reader.activeOfBusiness(businessId).stream().map(OrderChatQuery::viewOf).toList();
    }

    private static OrderChatView viewOf(OrderChatSnapshot snapshot) {
        return new OrderChatView(
            snapshot.orderId(), snapshot.reference(), snapshot.customerId(), snapshot.businessId(),
            snapshot.businessName(), snapshot.isPaid(), snapshot.isEnded());
    }
}
