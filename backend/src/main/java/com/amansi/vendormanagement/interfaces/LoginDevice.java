package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.domain.SessionSlot;
import org.jspecify.annotations.Nullable;

public enum LoginDevice {
    BROWSER,
    PHONE;

    static SessionSlot slotOf(@Nullable LoginDevice device) {
        return device == PHONE ? SessionSlot.PHONE : SessionSlot.MAIN;
    }
}
