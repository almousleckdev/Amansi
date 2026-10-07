package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.ArrivalEstimate;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record EstimatedArrivalResponse(Instant earliest, Instant latest) {

    static @Nullable EstimatedArrivalResponse from(@Nullable ArrivalEstimate estimate) {
        return estimate == null ? null : new EstimatedArrivalResponse(estimate.earliest(), estimate.latest());
    }
}
