package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.AdminDeliveryService;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/deliveries")
public class AdminDeliveryController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminDeliveryService service;

    public AdminDeliveryController(AdminDeliveryService service) {
        this.service = service;
    }

    @GetMapping
    public Page<AdminDeliveryResponse> list(
            @RequestParam(required = false, defaultValue = "") Set<DeliveryStatus> status,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(status, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(AdminDeliveryResponse::from);
    }

    @GetMapping("/{deliveryId}")
    public AdminDeliveryResponse get(@PathVariable UUID deliveryId) {
        return AdminDeliveryResponse.from(service.get(deliveryId));
    }

    @PostMapping("/{deliveryId}/redispatch")
    public AdminDeliveryResponse redispatch(@PathVariable UUID deliveryId) {
        return AdminDeliveryResponse.from(service.redispatch(deliveryId));
    }

    @PostMapping("/{deliveryId}/assign")
    public AdminDeliveryResponse assign(@PathVariable UUID deliveryId, @Valid @RequestBody AssignDriverRequest request) {
        return AdminDeliveryResponse.from(service.assignManually(deliveryId, request.driverId()));
    }
}
