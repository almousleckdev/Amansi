package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.cartordering.domain.TableBillPaymentStatus;
import com.amansi.cartordering.domain.TableBillPaymentSystemRepository;
import com.amansi.cartordering.domain.TableOrderStatus;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.PublicLocation;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.HashSet;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@NamedInterface
@Service
public class OrderPaymentQuery {

    private final OrderTransactions transactions;
    private final TableOrderTransactions tableTransactions;
    private final TableBillPaymentTransactions bills;
    private final OrderSystemRepository system;
    private final TableBillPaymentSystemRepository billSystem;
    private final StorefrontLocationQueryService locations;

    public OrderPaymentQuery(
            OrderTransactions transactions, TableOrderTransactions tableTransactions, TableBillPaymentTransactions bills,
            OrderSystemRepository system, TableBillPaymentSystemRepository billSystem,
            StorefrontLocationQueryService locations) {
        this.tableTransactions = tableTransactions;
        this.bills = bills;
        this.billSystem = billSystem;
        this.transactions = transactions;
        this.system = system;
        this.locations = locations;
    }

    public Optional<PayableOrder> findPayable(UUID customerId, UUID orderId) {
        return transactions.find(customerId, orderId)
            .map(order -> new PayableOrder(
                order.id(), order.customerId(), order.businessId(), order.quote().total(),
                order.status() == OrderStatus.PENDING_PAYMENT, restaurantCanTakeOrders(order.locationId())))
            .or(() -> tableTransactions.findOrder(customerId, orderId)
                .map(order -> new PayableOrder(
                    order.id(), order.customerId(), order.businessId(), order.total(),
                    order.status() == TableOrderStatus.PENDING_PAYMENT, restaurantCanTakeOrders(order.locationId()))))
            .or(() -> bills.findPayable(customerId, orderId)
                .map(bill -> new PayableOrder(
                    bill.id(), bill.customerId(), bill.businessId(), bill.amount(),
                    bill.status() == TableBillPaymentStatus.OPEN, true)));
    }

    private boolean restaurantCanTakeOrders(UUID locationId) {
        return locations.find(locationId, null).map(PublicLocation::canOrder).orElse(false);
    }

    public Set<UUID> closedWithoutFulfilmentAmong(Set<UUID> orderIds) {
        var closed = new HashSet<>(system.closedWithoutFulfilmentAmong(orderIds));
        closed.addAll(billSystem.cancelledAmong(orderIds));
        return closed;
    }
}
