package com.amansi.loyalty.interfaces;

import com.amansi.loyalty.application.ProgrammeView;
import org.jspecify.annotations.Nullable;

public record VendorLoyaltyResponse(@Nullable LoyaltyProgrammeResponse programme, long openCards, long giftsGiven) {

    static VendorLoyaltyResponse from(ProgrammeView view) {
        return new VendorLoyaltyResponse(
            view.programme() == null ? null : LoyaltyProgrammeResponse.from(view.programme()),
            view.figures().openCards(), view.figures().giftsGiven());
    }
}
