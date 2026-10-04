package com.amansi.addressesgeo.interfaces;

import com.amansi.addressesgeo.domain.Gender;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record SaveAddressRequest(
    @NotBlank String label,
    @NotNull Double latitude,
    @NotNull Double longitude,
    @NotBlank String landmark,
    @Nullable String deliveryNote,
    @NotBlank String recipientName,
    @NotBlank String recipientPhone,
    @Nullable Gender recipientGender,
    @Nullable String street,
    @Nullable String neighborhood,
    @Nullable String city,
    @Nullable String buildingDetails) {
}
