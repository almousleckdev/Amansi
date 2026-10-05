package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

public record PickupPoint(String name, String address, @Nullable String phoneNumber, GeoPoint point) {
}
