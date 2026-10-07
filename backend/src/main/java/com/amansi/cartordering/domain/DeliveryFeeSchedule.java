package com.amansi.cartordering.domain;

import java.util.List;
import java.util.OptionalLong;

public record DeliveryFeeSchedule(List<DeliveryFeeTier> tiers, DeliveryFeeRamp ramp) {

    public DeliveryFeeSchedule {
        tiers = List.copyOf(tiers);
        var previousUntil = 0L;
        for (var tier : tiers) {
            if (tier.untilMetersExclusive() <= previousUntil) {
                throw new IllegalArgumentException("delivery fee tiers must be in increasing distance order");
            }
            previousUntil = tier.untilMetersExclusive();
        }
        if (ramp.fromMeters() != previousUntil) {
            throw new IllegalArgumentException("the delivery fee ramp must start where the last tier ends");
        }
    }

    public long maxDeliveryMetersExclusive() {
        return ramp.untilMetersExclusive();
    }

    public long maxFee() {
        return Math.max(ramp.feeAtEnd(), tiers.stream().mapToLong(DeliveryFeeTier::fee).max().orElse(0));
    }

    public OptionalLong feeFor(long distanceMeters) {
        if (distanceMeters < 0) {
            throw new IllegalArgumentException("the distance must not be negative");
        }
        for (var tier : tiers) {
            if (distanceMeters < tier.untilMetersExclusive()) {
                return OptionalLong.of(tier.fee());
            }
        }
        if (distanceMeters < ramp.untilMetersExclusive()) {
            return OptionalLong.of(ramp.feeAt(distanceMeters));
        }
        return OptionalLong.empty();
    }
}
