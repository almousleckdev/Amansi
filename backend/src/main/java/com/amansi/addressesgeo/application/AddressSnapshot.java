package com.amansi.addressesgeo.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record AddressSnapshot(
    String label, double latitude, double longitude, String landmark, @Nullable String deliveryNote,
    @Nullable String street, @Nullable String neighborhood, @Nullable String city,
    @Nullable String buildingDetails) {
}
