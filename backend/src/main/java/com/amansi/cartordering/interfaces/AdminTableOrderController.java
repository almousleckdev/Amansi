package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.AdminTableOrderService;
import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.domain.PaymentMethod;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin/table-orders")
public class AdminTableOrderController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminTableOrderService service;
    private final TableOrderWindows windows;

    public AdminTableOrderController(AdminTableOrderService service, TableOrderWindows windows) {
        this.service = service;
        this.windows = windows;
    }

    @GetMapping
    public Page<AdminTableOrderResponse> list(
            @RequestParam(required = false) @Nullable PaymentMethod payment,
            @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.search(payment, search, PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(order -> AdminTableOrderResponse.from(order, windows));
    }
}
