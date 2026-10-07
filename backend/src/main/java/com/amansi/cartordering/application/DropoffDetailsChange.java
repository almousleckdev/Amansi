package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.DeliveryDetails;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record DropoffDetailsChange(
    String landmark,
    @Nullable String street,
    @Nullable String neighborhood,
    @Nullable String city,
    @Nullable String buildingDetails,
    @Nullable String note,
    @Nullable String recipientName,
    @Nullable String recipientPhone) {

    DeliveryDetails toDetails() {
        return new DeliveryDetails(
            landmark, street, neighborhood, city, buildingDetails, note, recipientName, recipientPhone);
    }
}
