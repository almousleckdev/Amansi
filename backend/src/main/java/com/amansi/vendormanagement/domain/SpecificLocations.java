package com.amansi.vendormanagement.domain;

import java.util.Set;
import java.util.UUID;

public record SpecificLocations(Set<UUID> locationIds) implements LocationScope {

    public SpecificLocations {
        if (locationIds == null || locationIds.isEmpty()) {
            throw new IllegalArgumentException("locationIds must not be empty");
        }
        locationIds = Set.copyOf(locationIds);
    }
}
