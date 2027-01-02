package com.amansi;

import org.assertj.core.api.Assertions;
import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;

class ModularityTests {

    static final ApplicationModules MODULES = ApplicationModules.of(BackendApplication.class);

    @Test
    void modulesAreVerified() {
        MODULES.verify();
    }

    @Test
    void expectedModulesAreDetected() {
        var names = MODULES.stream()
            .map(module -> module.getIdentifier().toString())
            .toList();

        var expected = java.util.List.of(
            "sharedkernel", "platform", "identityinfrastructure", "customeridentity",
            "driveridentity", "vendormanagement", "platformadmin", "catalog", "cartordering",
            "paymentscommission", "deliverydispatch", "promotions", "reviews",
            "booking", "notifications", "chat", "calls", "addressesgeo", "wishlist", "footprint", "referrals", "storefront",
            "loyalty", "regulars"
        );

        Assertions.assertThat(names)
            .containsExactlyInAnyOrderElementsOf(expected);
    }
}
