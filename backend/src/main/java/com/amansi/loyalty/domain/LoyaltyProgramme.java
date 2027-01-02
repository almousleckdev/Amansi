package com.amansi.loyalty.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record LoyaltyProgramme(
    UUID businessId, boolean active, int visitsNeeded, Money minimum, GiftDish dish, @Nullable Instant stoppedAt) {

    public LoyaltyProgramme {
        if (visitsNeeded < LoyaltyRule.FEWEST_VISITS || visitsNeeded > LoyaltyRule.MOST_VISITS) {
            throw new DomainException("a card needs 5 to 20 visits", "LOYALTY_VISITS_INVALID");
        }
        if (active != (stoppedAt == null)) {
            throw new IllegalArgumentException("only a stopped programme has an end");
        }
    }

    public static LoyaltyProgramme saved(
            @Nullable LoyaltyProgramme previous, UUID businessId, boolean active, int visitsNeeded, Money minimum,
            GiftDish dish, Instant now) {
        var alreadyStopped = previous == null ? null : previous.stoppedAt();
        var stoppedAt = active ? null : alreadyStopped == null ? now : alreadyStopped;
        return new LoyaltyProgramme(businessId, active, visitsNeeded, minimum, dish, stoppedAt);
    }

    public boolean counts(long paidMinorUnits) {
        return paidMinorUnits > 0 && paidMinorUnits >= minimum.amountMinorUnits();
    }

    public boolean fillsStartedCards(Instant now) {
        return stoppedAt == null || now.isBefore(stoppedAt.plus(LoyaltyRule.CARDS_OUTLIVE_THE_PROGRAMME));
    }
}
