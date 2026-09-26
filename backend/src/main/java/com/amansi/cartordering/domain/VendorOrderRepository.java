package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface VendorOrderRepository {

    Optional<Order> findById(UUID orderId);

    Page<Order> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest);

    Map<OrderStatus, Long> counts();

    boolean update(Order order, OrderStatus expectedStatus);
}
