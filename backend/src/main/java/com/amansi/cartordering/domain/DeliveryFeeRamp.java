package com.amansi.cartordering.domain;

public record DeliveryFeeRamp(long fromMeters, long untilMetersExclusive, long feeAtStart, long feeAtEnd, long roundingStep) {

    public DeliveryFeeRamp {
        if (fromMeters < 0 || untilMetersExclusive <= fromMeters || feeAtStart < 0 || feeAtEnd < feeAtStart
                || roundingStep <= 0) {
            throw new IllegalArgumentException("invalid delivery fee ramp");
        }
    }

    public long feeAt(long meters) {
        var span = untilMetersExclusive - fromMeters;
        var interpolated = feeAtStart + Math.floorDiv((feeAtEnd - feeAtStart) * (meters - fromMeters) * 2 + span, span * 2);
        var rounded = Math.floorDiv(interpolated + roundingStep / 2, roundingStep) * roundingStep;
        return Math.min(feeAtEnd, Math.max(feeAtStart, rounded));
    }
}
