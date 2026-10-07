package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.CustomerDeliveryService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/orders/{orderId}/delivery")
public class CustomerDeliveryController {

    private final CustomerDeliveryService service;

    public CustomerDeliveryController(CustomerDeliveryService service) {
        this.service = service;
    }

    @GetMapping
    public TrackingResponse get(@PathVariable UUID orderId) {
        var customerId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return TrackingResponse.from(service.trackingOf(customerId, orderId));
    }
}
