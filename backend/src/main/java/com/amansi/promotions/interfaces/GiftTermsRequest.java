package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.GiftTerms;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

public record GiftTermsRequest(@NotNull @Positive Long amount, @NotNull @Positive Long minimumOrder) {

    GiftTerms toTerms() {
        return new GiftTerms(amount, minimumOrder);
    }
}
