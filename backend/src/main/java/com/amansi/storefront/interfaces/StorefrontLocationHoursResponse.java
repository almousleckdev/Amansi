package com.amansi.storefront.interfaces;

import java.time.LocalTime;

public record StorefrontLocationHoursResponse(String day, LocalTime opensAt, LocalTime closesAt) {
}
