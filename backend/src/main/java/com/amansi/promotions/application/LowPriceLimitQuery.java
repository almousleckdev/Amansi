package com.amansi.promotions.application;

import com.amansi.promotions.domain.PromotionSettingsRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Optional;

@NamedInterface
@Service
public class LowPriceLimitQuery {

    private final PromotionSettingsRepository settings;

    public LowPriceLimitQuery(PromotionSettingsRepository settings) {
        this.settings = settings;
    }

    public Optional<Long> current() {
        return Optional.ofNullable(settings.lowPriceLimit());
    }
}
