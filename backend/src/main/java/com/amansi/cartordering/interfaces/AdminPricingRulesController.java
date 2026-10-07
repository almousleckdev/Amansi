package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.PricingRulesService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin/settings/pricing")
public class AdminPricingRulesController {

    private final PricingRulesService service;

    public AdminPricingRulesController(PricingRulesService service) {
        this.service = service;
    }

    @GetMapping
    public PricingRulesResponse current() {
        return PricingRulesResponse.from(service.current());
    }
}
