package com.amansi.loyalty.interfaces;

import com.amansi.loyalty.domain.CardOfCustomer;

import java.util.UUID;

public record LoyaltyCardResponse(
    UUID id, UUID businessId, UUID locationId, String businessName, int visits, int visitsNeeded, String dishName,
    long minimumMinorUnits, String currency) {

    static LoyaltyCardResponse from(CardOfCustomer held) {
        var card = held.card();
        return new LoyaltyCardResponse(
            card.id(), card.businessId(), card.locationId(), card.businessName(), card.visits(), card.visitsNeeded(),
            card.dish().name(), held.minimum().amountMinorUnits(), held.minimum().currency().name());
    }
}
