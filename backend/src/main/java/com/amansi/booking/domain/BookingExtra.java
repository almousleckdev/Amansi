package com.amansi.booking.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record BookingExtra(UUID extraId, String name, Money price) {
}
