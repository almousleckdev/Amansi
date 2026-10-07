package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PricingConfig;
import org.springframework.stereotype.Service;

@Service
public class PublicPricingService {

    private final PricingConfig pricing;

    public PublicPricingService(PricingConfig pricing) {
        this.pricing = pricing;
    }

    public PricingConfig rules() {
        return pricing;
    }
}
