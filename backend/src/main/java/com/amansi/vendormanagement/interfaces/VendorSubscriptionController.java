package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.SubscriptionService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/vendor/subscription")
public class VendorSubscriptionController {

    private final SubscriptionService service;

    public VendorSubscriptionController(SubscriptionService service) {
        this.service = service;
    }

    @GetMapping
    public SubscriptionDetailResponse mine() {
        return SubscriptionDetailResponse.from(service.mySubscription());
    }
}
