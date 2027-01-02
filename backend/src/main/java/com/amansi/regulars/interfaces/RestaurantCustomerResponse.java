package com.amansi.regulars.interfaces;

import com.amansi.regulars.application.RestaurantCustomer;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record RestaurantCustomerResponse(
    UUID id, @Nullable String firstName, @Nullable String avatarUrl, int visits, Instant lastVisitAt, boolean giftReady) {

    static RestaurantCustomerResponse from(RestaurantCustomer customer) {
        var loyalty = customer.loyalty();
        return new RestaurantCustomerResponse(
            customer.visits().customerId(), customer.face().firstName(), customer.face().avatarUrl(),
            customer.visits().total(), customer.visits().lastVisitAt(), loyalty != null && loyalty.giftReady());
    }
}
