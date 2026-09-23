package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

public record DriverEmergencyContact(String name, String relationship, String phone, @Nullable String address) {

    public DriverEmergencyContact {
        requireNonBlank(name, "emergency contact name");
        requireNonBlank(relationship, "emergency contact relationship");
        requireNonBlank(phone, "emergency contact phone");
    }

    private static void requireNonBlank(String value, String field) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(field + " must not be blank");
        }
    }
}
