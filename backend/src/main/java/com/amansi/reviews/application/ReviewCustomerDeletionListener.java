package com.amansi.reviews.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.reviews.domain.ReviewCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ReviewCustomerDeletionListener {

    private final ReviewCustomerDataEraser eraser;

    ReviewCustomerDeletionListener(ReviewCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
