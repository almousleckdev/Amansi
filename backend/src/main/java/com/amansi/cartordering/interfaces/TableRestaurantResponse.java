package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableVisitView;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record TableRestaurantResponse(
    UUID locationId, String businessName, String locationName, @Nullable String address, @Nullable String city,
    @Nullable String phoneNumber, @Nullable String logoUrl) {

    static TableRestaurantResponse of(TableVisitView view) {
        var visit = view.visit();
        var restaurant = view.restaurant();
        return restaurant == null
            ? new TableRestaurantResponse(
                visit.locationId(), visit.businessDisplayName(), visit.locationName(), null, null, null, null)
            : new TableRestaurantResponse(
                visit.locationId(), visit.businessDisplayName(), visit.locationName(), restaurant.address(), restaurant.city(),
                restaurant.businessPhoneNumber(), restaurant.businessLogoUrl());
    }
}
