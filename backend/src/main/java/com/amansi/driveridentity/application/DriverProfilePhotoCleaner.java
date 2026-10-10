package com.amansi.driveridentity.application;

import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class DriverProfilePhotoCleaner {

    private final StoredFileRemover fileRemover;

    DriverProfilePhotoCleaner(StoredFileRemover fileRemover) {
        this.fileRemover = fileRemover;
    }

    @ApplicationModuleListener
    void on(DriverProfilePhotoReplaced event) {
        fileRemover.remove(event.previousUrl());
    }
}
