package com.amansi.wishlist.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.wishlist.domain.WishlistCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class WishlistCustomerDeletionListener {

    private final WishlistCustomerDataEraser eraser;

    WishlistCustomerDeletionListener(WishlistCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
