package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.SupportContacts;
import org.jspecify.annotations.Nullable;

public record SupportContactsResponse(@Nullable String supportPhone, @Nullable String emergencyPhone) {

    static SupportContactsResponse from(SupportContacts contacts) {
        return new SupportContactsResponse(contacts.supportPhone(), contacts.emergencyPhone());
    }
}
