package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.PublicPricingService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/customer/pricing")
public class CustomerPricingController {

    private final PublicPricingService service;

    public CustomerPricingController(PublicPricingService service) {
        this.service = service;
    }

    @GetMapping
    public PricingRulesResponse rules() {
        return PricingRulesResponse.from(service.rules());
    }
}
