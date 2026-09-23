package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.AllLocations;
import com.amansi.vendormanagement.domain.LocationScope;
import com.amansi.vendormanagement.domain.SpecificLocations;
import org.jspecify.annotations.Nullable;

import java.util.Arrays;
import java.util.UUID;
import java.util.stream.Collectors;

final class LocationScopeCodec {

    static final String SCOPE_ALL = "ALL";
    static final String SCOPE_SPECIFIC = "SPECIFIC";

    private LocationScopeCodec() {
    }

    static String typeOf(LocationScope scope) {
        return scope instanceof AllLocations ? SCOPE_ALL : SCOPE_SPECIFIC;
    }

    static @Nullable String idsOf(LocationScope scope) {
        return scope instanceof SpecificLocations specific
            ? specific.locationIds().stream().map(UUID::toString).collect(Collectors.joining(","))
            : null;
    }

    static LocationScope decode(String scopeType, @Nullable String scopeIds) {
        if (SCOPE_ALL.equals(scopeType)) {
            return new AllLocations();
        }
        var ids = Arrays.stream(scopeIds.split(","))
            .map(UUID::fromString)
            .collect(Collectors.toSet());
        return new SpecificLocations(ids);
    }
}
