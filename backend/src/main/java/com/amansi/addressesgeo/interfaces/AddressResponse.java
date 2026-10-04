package com.amansi.addressesgeo.interfaces;

import com.amansi.addressesgeo.domain.Address;
import com.fasterxml.jackson.annotation.JsonProperty;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AddressResponse(
    UUID id,
    String label,
    double latitude,
    double longitude,
    String landmark,
    @Nullable String deliveryNote,
    @Nullable String recipientName,
    @Nullable String recipientPhone,
    @Nullable String recipientGender,
    @Nullable String street,
    @Nullable String neighborhood,
    @Nullable String city,
    @Nullable String buildingDetails,
    @JsonProperty("isDefault") boolean isDefault,
    Instant createdAt,
    Instant updatedAt) {

    public static AddressResponse from(Address address) {
        return new AddressResponse(
            address.id(), address.label(), address.pin().latitude(), address.pin().longitude(),
            address.landmark(), address.deliveryNote(), address.recipientName(), address.recipientPhone(),
            address.recipientGender() == null ? null : address.recipientGender().name(),
            address.street(), address.neighborhood(), address.city(), address.buildingDetails(),
            address.isDefault(), address.createdAt(), address.updatedAt());
    }
}
