package com.amansi.storefront.application;

import com.amansi.promotions.application.LowPriceLimitQuery;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class NearbyPromotionService {

    private static final int PER_BLOCK = 20;

    private final NearbyOffers offers;
    private final KnownRestaurants known;
    private final LowPriceLimitQuery lowPrice;

    NearbyPromotionService(NearbyOffers offers, KnownRestaurants known, LowPriceLimitQuery lowPrice) {
        this.offers = offers;
        this.known = known;
        this.lowPrice = lowPrice;
    }

    public NearbyPromotions near(@Nullable GeoPoint pin, @Nullable UUID customerId) {
        var limit = lowPrice.current();
        var knownToCustomer = known.of(customerId);
        var byPrice = offers.dishesAt(offers.orderablePlaces(pin).values(), customerId).stream()
            .collect(Collectors.partitioningBy(promoted -> promoted.offer().price() <= limit.orElse(0L)));
        return new NearbyPromotions(
            PromotedDish.recommended(byPrice.get(false), knownToCustomer, PER_BLOCK),
            PromotedDish.recommended(byPrice.get(true), knownToCustomer, PER_BLOCK),
            limit.map(amount -> Money.of(amount, CurrencyCode.XOF)).orElse(null));
    }
}
