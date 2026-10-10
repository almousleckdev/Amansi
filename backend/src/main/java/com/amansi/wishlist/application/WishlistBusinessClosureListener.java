package com.amansi.wishlist.application;

import com.amansi.vendormanagement.application.VendorBusinessClosed;
import com.amansi.wishlist.domain.WishlistBusinessDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class WishlistBusinessClosureListener {

    private final WishlistBusinessDataEraser eraser;

    WishlistBusinessClosureListener(WishlistBusinessDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        eraser.eraseFor(event.businessId());
    }
}
