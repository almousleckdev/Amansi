package com.amansi.regulars.application;

import org.jspecify.annotations.Nullable;

public record RestaurantCustomerDetail(RestaurantCustomer customer, @Nullable String favouriteDish, int missedBookings) {
}
