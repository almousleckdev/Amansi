package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.DropoffDetailsChange;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record DeliveryDetailsRequest(
    @NotBlank @Size(max = 200) String landmark,
    @Nullable @Size(max = 200) String street,
    @Nullable @Size(max = 100) String neighborhood,
    @Nullable @Size(max = 100) String city,
    @Nullable @Size(max = 200) String buildingDetails,
    @Nullable @Size(max = 200) String note,
    @Nullable @Size(max = 100) String recipientName,
    @Nullable String recipientPhone) {

    DropoffDetailsChange toChange() {
        return new DropoffDetailsChange(
            landmark, street, neighborhood, city, buildingDetails, note, recipientName, recipientPhone);
    }
}
