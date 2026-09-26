package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.DeliveryChoice;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CheckoutRequest(
    @Nullable UUID addressId,
    @Nullable Double latitude,
    @Nullable Double longitude,
    @Nullable String landmark,
    @Nullable String label,
    @Nullable String deliveryNote,
    @Nullable @Valid ExpectedTotal expectedTotal) {

    public record ExpectedTotal(@NotNull Long amountMinorUnits, @NotNull String currency) {

        Money toMoney() {
            return Money.of(amountMinorUnits, CurrencyCode.valueOf(currency));
        }
    }

    DeliveryChoice toChoice() {
        return new DeliveryChoice(addressId, latitude, longitude, landmark, label, deliveryNote);
    }

    Money requiredExpectedTotal() {
        if (expectedTotal == null) {
            throw new IllegalArgumentException("expectedTotal is required");
        }
        return expectedTotal.toMoney();
    }
}
