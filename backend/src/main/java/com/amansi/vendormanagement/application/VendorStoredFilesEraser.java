package com.amansi.vendormanagement.application;

import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class VendorStoredFilesEraser {

    private final StoredFileRemover fileRemover;

    VendorStoredFilesEraser(StoredFileRemover fileRemover) {
        this.fileRemover = fileRemover;
    }

    @ApplicationModuleListener
    void on(VendorStaffAccountDeleted event) {
        event.storedFileUrls().forEach(fileRemover::remove);
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        event.storedFileUrls().forEach(fileRemover::remove);
    }
}
