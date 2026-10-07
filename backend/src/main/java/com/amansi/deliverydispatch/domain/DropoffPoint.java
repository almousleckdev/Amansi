package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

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
}
