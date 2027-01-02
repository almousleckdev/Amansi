package com.amansi.loyalty.domain;

import java.util.UUID;

public record LoyaltyCard(
    UUID id, UUID businessId, UUID customerId, UUID locationId, String businessName, int visitsNeeded, GiftDish dish,
    int visits) {

    public static LoyaltyCard started(LoyaltyProgramme programme, CountedVisit visit) {
        return new LoyaltyCard(
            UUID.randomUUID(), visit.businessId(), visit.customerId(), visit.locationId(), visit.businessName(),
            programme.visitsNeeded(), programme.dish(), 0);
    }

    public LoyaltyCard stamped() {
        return withVisits(visits + 1);
    }

    public LoyaltyCard withoutOneVisit() {
        return withVisits(visits - 1);
    }

    public boolean isFull() {
        return visits >= visitsNeeded;
    }

    private LoyaltyCard withVisits(int counted) {
        return new LoyaltyCard(id, businessId, customerId, locationId, businessName, visitsNeeded, dish, counted);
    }
}
