package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@NamedInterface
@Service
public class OrderPaymentQuery {

    private final OrderTransactions transactions;
    private final OrderSystemRepository system;

    public OrderPaymentQuery(OrderTransactions transactions, OrderSystemRepository system) {
        this.transactions = transactions;
        this.system = system;
    }

    public Optional<PayableOrder> findPayable(UUID customerId, UUID orderId) {
        return transactions.find(customerId, orderId)
            .map(order -> new PayableOrder(
                order.id(), order.customerId(), order.businessId(), order.quote().total(),
                order.status() == OrderStatus.PENDING_PAYMENT));
    }

    public Set<UUID> closedWithoutFulfilmentAmong(Set<UUID> orderIds) {
        return system.closedWithoutFulfilmentAmong(orderIds);
    }
}
