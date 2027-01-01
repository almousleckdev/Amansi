package com.amansi.promotions.application;

import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.LineDiscount;
import com.amansi.promotions.domain.OfferUsage;
import com.amansi.promotions.domain.OrderedDish;
import com.amansi.promotions.domain.PricingContext;
import com.amansi.promotions.domain.PricingEngine;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.promotions.domain.UsageRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@NamedInterface
@Service
public class DishOfferService {

    private static final UUID GUEST = new UUID(0, 0);

    private final PromotionRepository promotions;
    private final UsageRepository usage;
    private final Clock clock;

    public DishOfferService(
            @Qualifier("adminPromotionRepository") PromotionRepository promotions, UsageRepository usage, Clock clock) {
        this.promotions = promotions;
        this.usage = usage;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public List<DishOffer> offersAt(List<LocationDishes> places, @Nullable UUID customerId) {
        var now = clock.instant();
        var customer = customerId == null ? GUEST : customerId;
        var businesses = places.stream().map(LocationDishes::businessId).distinct().toList();
        var live = promotions.liveOf(businesses, now).stream()
            .filter(promotion -> !promotion.selection().isWholeMenu())
            .collect(Collectors.groupingBy(Promotion::businessId));
        var used = usage.promotionUsage(live.values().stream().flatMap(List::stream).map(Promotion::id).toList(), customer);
        return places.stream()
            .filter(place -> live.containsKey(place.businessId()))
            .flatMap(place -> offersOn(place, live.get(place.businessId()), used, customer, now))
            .toList();
    }

    private static Stream<DishOffer> offersOn(
            LocationDishes place, List<Promotion> live, Map<UUID, OfferUsage> used, UUID customer, Instant now) {
        return place.dishes().stream().map(dish -> offerOn(place, dish, live, used, customer, now)).flatMap(Optional::stream);
    }

    private static Optional<DishOffer> offerOn(
            LocationDishes place, OrderedDish dish, List<Promotion> live, Map<UUID, OfferUsage> used, UUID customer, Instant now) {
        var two = new OrderedDish(dish.productId(), dish.groupIds(), 2, dish.unitPrice(), dish.basePrice());
        return bestOn(place, dish, live, used, customer, now)
            .map(discount -> offer(place, dish, discount, live, dish.total() - discount.amount()))
            .or(() -> bestOn(place, two, oneFreeOf(live), used, customer, now)
                .map(discount -> offer(place, dish, discount, live, dish.total())));
    }

    private static List<Promotion> oneFreeOf(List<Promotion> live) {
        return live.stream().filter(promotion -> promotion.terms().kind() == DiscountKind.ONE_FREE).toList();
    }

    private static Optional<LineDiscount> bestOn(
            LocationDishes place, OrderedDish dish, List<Promotion> live, Map<UUID, OfferUsage> used, UUID customer, Instant now) {
        var orderedAlone = new PricingContext(
            customer, false, place.businessId(), place.locationId(), List.of(dish), 0, 0, List.of(), now,
            BookingLocationQueryService.operatingZone());
        return PricingEngine.price(orderedAlone, live, used, Map.of(), Map.of()).lineDiscounts().stream().findFirst();
    }

    private static DishOffer offer(
            LocationDishes place, OrderedDish dish, LineDiscount discount, List<Promotion> live, long price) {
        var promotion = live.stream().filter(candidate -> candidate.id().equals(discount.promotionId())).findFirst().orElseThrow();
        var terms = promotion.terms();
        var saving = terms.kind() == DiscountKind.ONE_FREE ? discount.amount() / 2 : discount.amount();
        return new DishOffer(
            place.locationId(), dish.productId(), promotion.id(), price, saving, terms.kind().name(), terms.value(),
            promotion.details().window().until(), promotion.details().feastId());
    }
}
