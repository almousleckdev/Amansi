package com.amansi.driveridentity.application;

import org.jspecify.annotations.Nullable;

public record SelfProfileChanges(
    @Nullable String province, String city, @Nullable String vehicleColor, String emergencyName, String emergencyRelationship,
    String emergencyPhone, @Nullable String emergencyAddress) {
}
