package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

import java.util.Objects;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public record DropoffPoint(
    GeoPoint point,
    String landmark,
    @Nullable String street,
    @Nullable String neighborhood,
    @Nullable String city,
    @Nullable String buildingDetails,
    @Nullable String note,
    @Nullable String recipientName,
    @Nullable String recipientPhone) {

    public String address() {
        return Stream.of(buildingDetails, street, neighborhood, city)
            .filter(Objects::nonNull)
            .collect(Collectors.joining(", "));
    }
}
