package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.AllLocations;
import com.amansi.vendormanagement.domain.LocationScope;
import com.amansi.vendormanagement.domain.SpecificLocations;
import jakarta.validation.constraints.NotBlank;
import org.jspecify.annotations.Nullable;

import java.util.Set;
import java.util.UUID;

public record LocationScopeRequest(@NotBlank String type, @Nullable Set<UUID> locationIds) {

    public LocationScope toDomain() {
        return switch (type) {
            case "ALL" -> new AllLocations();
            case "SPECIFIC" -> new SpecificLocations(locationIds);
            default -> throw new IllegalArgumentException("unknown location scope type: " + type);
        };
    }
}
