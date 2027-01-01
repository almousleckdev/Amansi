package com.amansi.promotions.application;

import com.amansi.promotions.domain.LocationOwnership;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class ActivePromotionService {

    private final PromotionRepository promotions;
    private final LocationOwnership locations;
    private final Clock clock;

    public ActivePromotionService(
            @Qualifier("adminPromotionRepository") PromotionRepository promotions, LocationOwnership locations, Clock clock) {
        this.promotions = promotions;
        this.locations = locations;
        this.clock = clock;
    }

    public List<Promotion> at(UUID locationId) {
        var now = clock.instant();
        return locations.businessOf(locationId)
            .map(businessId -> promotions.liveAt(businessId, locationId, now).stream()
                .filter(promotion -> promotion.isForEveryDishAllDay() && promotion.appliesTo(businessId, locationId))
                .toList())
            .orElse(List.of());
    }
}
