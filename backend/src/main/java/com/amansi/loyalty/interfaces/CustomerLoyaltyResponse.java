package com.amansi.loyalty.interfaces;

import com.amansi.loyalty.application.CustomerLoyalty;

import java.util.List;

public record CustomerLoyaltyResponse(List<LoyaltyCardResponse> cards, List<LoyaltyGiftResponse> gifts) {

    static CustomerLoyaltyResponse from(CustomerLoyalty loyalty) {
        return new CustomerLoyaltyResponse(
            loyalty.cards().stream().map(LoyaltyCardResponse::from).toList(),
            loyalty.gifts().stream().map(LoyaltyGiftResponse::from).toList());
    }
}
