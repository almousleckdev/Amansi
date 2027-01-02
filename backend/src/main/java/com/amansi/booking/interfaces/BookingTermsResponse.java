package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingTerms;
import com.amansi.booking.domain.PartyRule;

import java.util.List;

public record BookingTermsResponse(int largestParty, int largestGroup, List<ExtraOfferResponse> extras) {

    static BookingTermsResponse from(BookingTerms terms) {
        return new BookingTermsResponse(terms.largestParty(), PartyRule.LARGEST, ExtraOfferResponse.listOf(terms.extras()));
    }
}
