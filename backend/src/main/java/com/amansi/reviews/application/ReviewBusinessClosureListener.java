package com.amansi.reviews.application;

import com.amansi.vendormanagement.application.VendorBusinessClosed;
import com.amansi.reviews.domain.ReviewBusinessDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ReviewBusinessClosureListener {

    private final ReviewBusinessDataEraser eraser;

    ReviewBusinessClosureListener(ReviewBusinessDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        eraser.eraseFor(event.businessId());
    }
}
