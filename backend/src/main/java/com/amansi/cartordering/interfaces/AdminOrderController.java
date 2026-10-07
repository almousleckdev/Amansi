package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.AdminOrderService;
import com.amansi.cartordering.domain.AdminOrderFilter;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Duration;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/orders")
public class AdminOrderController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminOrderService service;
    private final Duration paymentWindow;

    public AdminOrderController(
            AdminOrderService service, @Value("${amansi.orders.payment-expiry-minutes:15}") long paymentExpiryMinutes) {
        this.service = service;
        this.paymentWindow = Duration.ofMinutes(paymentExpiryMinutes);
    }

    @GetMapping
    public Page<AdminOrderResponse> list(
            @RequestParam(required = false) @Nullable String status,
            @RequestParam(required = false) @Nullable String search,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var filter = new AdminOrderFilter(
            OrderStatusFilter.parse(status), search, from == null ? null : from.atStartOfDay(ZoneOffset.UTC).toInstant(),
            to == null ? null : to.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant());
        return service.search(filter, PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(order -> AdminOrderResponse.from(order, paymentWindow));
    }

    @GetMapping("/{orderId}")
    public AdminOrderResponse get(@PathVariable UUID orderId) {
        return AdminOrderResponse.from(service.get(orderId), paymentWindow);
    }
}
