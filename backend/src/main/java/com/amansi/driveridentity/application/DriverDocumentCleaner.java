package com.amansi.driveridentity.application;

import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class DriverDocumentCleaner {

    private final StoredFileRemover fileRemover;

    DriverDocumentCleaner(StoredFileRemover fileRemover) {
        this.fileRemover = fileRemover;
    }

    @ApplicationModuleListener
    void on(DriverDocumentReplaced event) {
        fileRemover.remove(event.previousUrl());
    }
}
