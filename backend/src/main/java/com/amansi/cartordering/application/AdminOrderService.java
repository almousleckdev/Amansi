package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.AdminOrderRepository;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.Set;
import java.util.UUID;

@Service
public class AdminOrderService {

    private final AdminOrderRepository repository;

    public AdminOrderService(AdminOrderRepository repository) {
        this.repository = repository;
    }

    @RequiresPermission(Permission.ORDER_READ)
    public Page<Order> search(Set<OrderStatus> statuses, @Nullable String text, PageRequest pageRequest) {
        return repository.search(statuses, text, pageRequest);
    }

    @RequiresPermission(Permission.ORDER_READ)
    public Order get(UUID orderId) {
        return repository.findById(orderId).orElseThrow(() -> new ResourceNotFoundException("order not found"));
    }
}
