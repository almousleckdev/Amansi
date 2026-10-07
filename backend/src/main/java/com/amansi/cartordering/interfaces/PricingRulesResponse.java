package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.PricingConfig;

import java.util.List;

public record PricingRulesResponse(
    String currency,
    int commissionBasisPoints,
    long minimumOrder,
    long driverFee,
    List<FeeTierResponse> tiers,
    FeeRampResponse ramp,
    long maxDeliveryMetersExclusive) {

    static PricingRulesResponse from(PricingConfig config) {
        var schedule = config.deliveryFees();
        var ramp = schedule.ramp();
        return new PricingRulesResponse(
            "XOF", config.commissionBasisPoints(), config.minimumOrder(), config.driverFee(),
            schedule.tiers().stream().map(tier -> new FeeTierResponse(tier.untilMetersExclusive(), tier.fee())).toList(),
            new FeeRampResponse(ramp.fromMeters(), ramp.untilMetersExclusive(), ramp.feeAtStart(), ramp.feeAtEnd()),
            schedule.maxDeliveryMetersExclusive());
    }
}
