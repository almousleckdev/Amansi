package com.amansi.loyalty.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.loyalty.application.CustomerLoyaltyService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/customer/loyalty")
public class CustomerLoyaltyController {

    private final CustomerLoyaltyService loyalty;

    CustomerLoyaltyController(CustomerLoyaltyService loyalty) {
        this.loyalty = loyalty;
    }

    @GetMapping
    public CustomerLoyaltyResponse own() {
        return CustomerLoyaltyResponse.from(
            loyalty.of(AuthenticatedActorContext.current().orElseThrow().accountId()));
    }
}
