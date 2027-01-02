package com.amansi.booking.interfaces;

import com.amansi.booking.domain.ExtraOffer;

import java.util.List;
import java.util.UUID;

public record ExtraOfferResponse(UUID id, String name, BookingPriceResponse price, int daysAhead) {

    static List<ExtraOfferResponse> listOf(List<ExtraOffer> offers) {
        return offers.stream()
            .map(offer -> new ExtraOfferResponse(
                offer.id(), offer.name(), BookingPriceResponse.of(offer.price()), offer.daysAhead()))
            .toList();
    }
}
