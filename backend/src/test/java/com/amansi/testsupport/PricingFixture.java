package com.amansi.testsupport;

import com.amansi.cartordering.domain.DeliveryFeeRamp;
import com.amansi.cartordering.domain.DeliveryFeeSchedule;
import com.amansi.cartordering.domain.DeliveryFeeTier;
import com.amansi.cartordering.domain.PricingConfig;

import java.util.List;

public final class PricingFixture {

    private PricingFixture() {
    }

    public static DeliveryFeeSchedule schedule() {
        return new DeliveryFeeSchedule(
            List.of(new DeliveryFeeTier(3000, 500), new DeliveryFeeTier(6000, 1000)),
            new DeliveryFeeRamp(6000, 16000, 1500, 2000, 50));
    }

    public static PricingConfig defaults() {
        return new PricingConfig(schedule(), 1500, 0, 5000);
    }
}
