package com.amansi.booking.application;

import com.amansi.booking.domain.ExtraOffer;

import java.util.List;

public record BookingTerms(int largestParty, List<ExtraOffer> extras) {
}
