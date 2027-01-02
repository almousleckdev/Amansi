package com.amansi.booking.interfaces;

import com.amansi.booking.domain.ExtraOffer;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.List;

public record ExtraOffersRequest(@NotNull @Size(max = ExtraOffer.MOST) List<@Valid ExtraOfferRequest> extras) {

    List<ExtraOffer> toOffers() {
        return extras.stream().map(ExtraOfferRequest::toOffer).toList();
    }
}
