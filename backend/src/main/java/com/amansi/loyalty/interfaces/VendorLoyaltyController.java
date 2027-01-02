package com.amansi.loyalty.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.loyalty.application.LoyaltyProgrammeService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/vendor/loyalty")
public class VendorLoyaltyController {

    private final LoyaltyProgrammeService programmes;

    VendorLoyaltyController(LoyaltyProgrammeService programmes) {
        this.programmes = programmes;
    }

    @GetMapping
    public VendorLoyaltyResponse own() {
        return VendorLoyaltyResponse.from(programmes.own());
    }

    @PutMapping
    public VendorLoyaltyResponse save(@Valid @RequestBody LoyaltyProgrammeRequest request) {
        return VendorLoyaltyResponse.from(programmes.save(
            AuthenticatedActorContext.current().orElseThrow().accountId(), request.toChange()));
    }

    @PostMapping("/dish-replacement")
    public VendorLoyaltyResponse replaceDish(@Valid @RequestBody GiftDishReplacementRequest request) {
        return VendorLoyaltyResponse.from(programmes.replaceDish(request.productId(), request.replacementId()));
    }
}
