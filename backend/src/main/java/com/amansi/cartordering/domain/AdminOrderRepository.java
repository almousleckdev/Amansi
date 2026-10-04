package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface AdminOrderRepository {

    Page<Order> search(Set<OrderStatus> statuses, @Nullable String text, PageRequest pageRequest);

    Optional<Order> findById(UUID orderId);
}
