package com.amansi.reviews.application;

import com.amansi.driveridentity.application.DriverAccountDeleted;
import com.amansi.reviews.domain.ReviewDriverDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ReviewDriverDeletionListener {

    private final ReviewDriverDataEraser eraser;

    ReviewDriverDeletionListener(ReviewDriverDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(DriverAccountDeleted event) {
        eraser.eraseFor(event.driverId());
    }
}
