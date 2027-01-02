package com.amansi.regulars.application;

import com.amansi.cartordering.domain.GuestVisits;
import com.amansi.customeridentity.application.CustomerFace;
import com.amansi.loyalty.domain.GuestLoyalty;
import org.jspecify.annotations.Nullable;

public record RestaurantCustomer(CustomerFace face, GuestVisits visits, @Nullable GuestLoyalty loyalty) {
}
