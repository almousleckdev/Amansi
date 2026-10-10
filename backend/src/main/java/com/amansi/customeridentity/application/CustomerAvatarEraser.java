package com.amansi.customeridentity.application;

import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class CustomerAvatarEraser {

    private final StoredFileRemover fileRemover;

    CustomerAvatarEraser(StoredFileRemover fileRemover) {
        this.fileRemover = fileRemover;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        if (event.avatarUrl() != null) {
            fileRemover.remove(event.avatarUrl());
        }
    }
}
