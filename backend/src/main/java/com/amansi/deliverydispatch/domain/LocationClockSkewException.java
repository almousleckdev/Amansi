package com.amansi.deliverydispatch.domain;

import com.amansi.platform.api.DomainException;

public class LocationClockSkewException extends DomainException {

    public static final String CODE = "LOCATION_CLOCK_SKEW";

    public LocationClockSkewException() {
        super("The date and time of the phone are wrong. Set the phone to automatic date and time.", CODE);
    }
}
