package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

public record DriverPersonalInfo(String firstName, String lastName, @Nullable String province, String city) {

    public DriverPersonalInfo {
        requireNonBlank(firstName, "first name");
        requireNonBlank(lastName, "last name");
        requireNonBlank(city, "city");
    }

    private static void requireNonBlank(String value, String field) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(field + " must not be blank");
        }
    }
}
