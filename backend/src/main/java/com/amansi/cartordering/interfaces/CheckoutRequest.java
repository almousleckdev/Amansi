package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.DeliveryChoice;
import com.amansi.sharedkernel.Money;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record CheckoutRequest(
    @Nullable UUID addressId,
    @Nullable Double latitude,
    @Nullable Double longitude,
    @Nullable String landmark,
    @Nullable String label,
    @Nullable String deliveryNote,
    @NotBlank String recipientName,
    @NotBlank String recipientPhone,
    @Nullable String street,
    @Nullable String neighborhood,
    @Nullable String city,
    @Nullable String buildingDetails,
    @Nullable @Valid ExpectedTotal expectedTotal,
    @Nullable @Size(max = 3) List<@Size(max = 20) String> couponCodes,
    @Nullable UUID requestId) {

    DeliveryChoice toChoice() {
        return new DeliveryChoice(
            addressId, latitude, longitude, landmark, label, deliveryNote, recipientName, recipientPhone, street,
            neighborhood, city, buildingDetails);
    }

    List<String> codes() {
        return couponCodes == null ? List.of() : couponCodes;
    }

    Money requiredExpectedTotal() {
        if (expectedTotal == null) {
            throw new IllegalArgumentException("expectedTotal is required");
        }
        return expectedTotal.toMoney();
    }
}
