package com.amansi.deliverydispatch.domain;

import com.amansi.platform.api.DomainException;

public class LocationMockedException extends DomainException {

    public static final String CODE = "LOCATION_MOCKED";

    public LocationMockedException() {
        super("The phone reports a simulated location. Turn off mock locations to work.", CODE);
    }
}
