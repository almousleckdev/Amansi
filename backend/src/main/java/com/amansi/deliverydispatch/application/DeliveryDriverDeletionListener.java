package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.driveridentity.application.DriverAccountDeleted;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class DeliveryDriverDeletionListener {

    private final DriverLocationStore locationStore;

    DeliveryDriverDeletionListener(DriverLocationStore locationStore) {
        this.locationStore = locationStore;
    }

    @ApplicationModuleListener
    void on(DriverAccountDeleted event) {
        locationStore.forget(event.driverId());
    }
}
