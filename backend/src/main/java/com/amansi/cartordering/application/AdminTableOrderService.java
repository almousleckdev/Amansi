package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.AdminTableOrder;
import com.amansi.cartordering.domain.AdminTableOrderRepository;
import com.amansi.cartordering.domain.PaymentMethod;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

@Service
public class AdminTableOrderService {

    private final AdminTableOrderRepository repository;

    public AdminTableOrderService(AdminTableOrderRepository repository) {
        this.repository = repository;
    }

    @RequiresPermission(Permission.ORDER_READ)
    public Page<AdminTableOrder> search(
            @Nullable PaymentMethod payment, @Nullable String text, PageRequest pageRequest) {
        return repository.search(payment, text, pageRequest);
    }
}
