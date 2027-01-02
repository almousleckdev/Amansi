package com.amansi.loyalty.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.loyalty.domain.LoyaltySystemRepository;
import com.amansi.vendormanagement.application.VendorBusinessClosed;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class LoyaltyErasureListener {

    private final LoyaltySystemRepository loyalty;

    LoyaltyErasureListener(LoyaltySystemRepository loyalty) {
        this.loyalty = loyalty;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        loyalty.eraseCustomer(event.customerId());
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        loyalty.eraseBusiness(event.businessId());
    }
}
