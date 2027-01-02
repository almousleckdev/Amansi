package com.amansi.regulars.interfaces;

import com.amansi.regulars.application.RestaurantCustomerDetail;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record RestaurantCustomerDetailResponse(
    UUID id, @Nullable String firstName, @Nullable String avatarUrl, int deliveries, int tableVisits, Instant lastVisitAt,
    @Nullable String favouriteDish, int missedBookings, boolean giftReady, @Nullable GuestCardResponse card) {

    static RestaurantCustomerDetailResponse from(RestaurantCustomerDetail detail) {
        var customer = detail.customer();
        var visits = customer.visits();
        var loyalty = customer.loyalty();
        return new RestaurantCustomerDetailResponse(
            visits.customerId(), customer.face().firstName(), customer.face().avatarUrl(), visits.deliveries(),
            visits.tableVisits(), visits.lastVisitAt(), detail.favouriteDish(), detail.missedBookings(),
            loyalty != null && loyalty.giftReady(), GuestCardResponse.from(loyalty));
    }
}
