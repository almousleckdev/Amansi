package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.VendorOrderService;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.VendorOrderSort;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Arrays;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/orders")
public class VendorOrderController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorOrderService service;

    public VendorOrderController(VendorOrderService service) {
        this.service = service;
    }

    @GetMapping
    public Page<VendorOrderResponse> list(
            @RequestParam(required = false) @Nullable String status,
            @RequestParam(defaultValue = "newest") String sort,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.list(statusesOf(status), sortOf(sort), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(VendorOrderResponse::from);
    }

    @GetMapping("/counts")
    public Map<String, Long> counts() {
        var counts = new LinkedHashMap<String, Long>();
        service.counts().forEach((orderStatus, total) -> counts.put(orderStatus.name(), total));
        return counts;
    }

    @GetMapping("/{orderId}")
    public VendorOrderResponse get(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.get(orderId));
    }

    @PostMapping("/{orderId}/accept")
    public VendorOrderResponse accept(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.accept(orderId));
    }

    @PostMapping("/{orderId}/reject")
    public VendorOrderResponse reject(@PathVariable UUID orderId, @Valid @RequestBody ReasonRequest request) {
        return VendorOrderResponse.from(service.reject(orderId, request.reason()));
    }

    @PostMapping("/{orderId}/prepare")
    public VendorOrderResponse prepare(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.startPreparing(orderId));
    }

    @PostMapping("/{orderId}/ready")
    public VendorOrderResponse ready(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.markReady(orderId));
    }

    @PostMapping("/{orderId}/cancel")
    public VendorOrderResponse cancel(@PathVariable UUID orderId, @Valid @RequestBody ReasonRequest request) {
        return VendorOrderResponse.from(service.cancel(orderId, request.reason()));
    }

    private static Set<OrderStatus> statusesOf(@Nullable String status) {
        if (status == null || status.isBlank()) {
            return EnumSet.noneOf(OrderStatus.class);
        }
        try {
            var statuses = EnumSet.noneOf(OrderStatus.class);
            Arrays.stream(status.split(",")).map(String::trim).map(OrderStatus::valueOf).forEach(statuses::add);
            return statuses;
        } catch (IllegalArgumentException unknown) {
            throw new IllegalArgumentException("unknown order status");
        }
    }

    private static VendorOrderSort sortOf(String sort) {
        return switch (sort) {
            case "newest" -> VendorOrderSort.NEWEST;
            case "oldest" -> VendorOrderSort.OLDEST;
            default -> throw new IllegalArgumentException("sort must be newest or oldest");
        };
    }
}
