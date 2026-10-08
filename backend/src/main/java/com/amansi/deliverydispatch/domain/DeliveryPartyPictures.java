package com.amansi.deliverydispatch.domain;

import org.jspecify.annotations.Nullable;

public record DeliveryPartyPictures(@Nullable String restaurantLogoUrl, @Nullable String customerPhotoUrl) {

    public static DeliveryPartyPictures none() {
        return new DeliveryPartyPictures(null, null);
    }
}
