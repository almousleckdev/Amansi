package com.amansi.promotions.application;

import com.amansi.catalog.application.DishPriceRaiseRequested;
import com.amansi.platform.api.ConflictException;
import com.amansi.promotions.domain.OrderedDish;
import com.amansi.promotions.domain.PromotionRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Map;

@Component
class PromotedDishPriceGuard {

    private final PromotionRepository promotions;
    private final Clock clock;

    PromotedDishPriceGuard(@Qualifier("tenantPromotionRepository") PromotionRepository promotions, Clock clock) {
        this.promotions = promotions;
        this.clock = clock;
    }

    @EventListener
    void on(DishPriceRaiseRequested event) {
        var dish = new OrderedDish(event.productId(), event.groupIds(), 1, 0);
        if (promotions.publishedOf(event.businessId(), clock.instant()).stream()
                .anyMatch(promotion -> promotion.selection().covers(dish))) {
            throw new ConflictException("the price of a dish in promotion cannot be raised", "DISH_IN_PROMOTION", Map.of());
        }
    }
}
