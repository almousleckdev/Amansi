package com.amansi.promotions.domain;

import com.amansi.platform.api.DomainException;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public final class OfferRules {

    private OfferRules() {
    }

    public static void validate(PromotionOwner owner, @Nullable UUID businessId, DiscountTerms terms, Funding funding) {
        if (owner == PromotionOwner.VENDOR && businessId == null) {
            throw new IllegalArgumentException("a restaurant's offer belongs to its business");
        }
        if (owner == PromotionOwner.PLATFORM && businessId != null) {
            throw new IllegalArgumentException("an offer from Naddina belongs to no business");
        }
        if (owner == PromotionOwner.VENDOR && funding.party() != FundingParty.VENDOR) {
            throw new DomainException("a restaurant can only fund its own offers");
        }
        if (owner == PromotionOwner.VENDOR && terms.target() != DiscountTarget.FOOD) {
            throw new DomainException("a restaurant can only discount its food");
        }
        if (owner == PromotionOwner.VENDOR && terms.isPercentage() && terms.value() > RestaurantDiscountLimit.MAX_BASIS_POINTS) {
            throw new DomainException("a restaurant's discount is at most 70%", "DISCOUNT_TOO_HIGH");
        }
        if (owner == PromotionOwner.PLATFORM && funding.party() != FundingParty.PLATFORM) {
            throw new DomainException("an offer from Naddina that charges a restaurant needs that restaurant's consent, which is not available yet");
        }
    }
}
