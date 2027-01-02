package com.amansi.booking.interfaces;

import com.amansi.booking.domain.BookingExtra;

import java.util.List;
import java.util.UUID;

public record BookingExtraResponse(UUID id, String name, BookingPriceResponse price) {

    static List<BookingExtraResponse> listOf(List<BookingExtra> extras) {
        return extras.stream()
            .map(extra -> new BookingExtraResponse(extra.extraId(), extra.name(), BookingPriceResponse.of(extra.price())))
            .toList();
    }
}
