package com.amansi.driveridentity.domain;

public record DriverPersonalInfo(String firstName, String lastName, String province, String city) {

    public DriverPersonalInfo {
        requireNonBlank(firstName, "first name");
        requireNonBlank(lastName, "last name");
        requireNonBlank(province, "province");
        requireNonBlank(city, "city");
    }

    private static void requireNonBlank(String value, String field) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(field + " must not be blank");
        }
    }
}
