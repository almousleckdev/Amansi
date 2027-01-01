package com.amansi.storefront.application;

import com.amansi.promotions.application.FeastCampaignQuery;
import com.amansi.promotions.application.LiveCampaign;
import com.amansi.promotions.application.WholeMenuOffer;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
public class NearbyCampaignService {

    private static final int MOST_DISHES = 50;

    private final FeastCampaignQuery campaigns;
    private final NearbyOffers offers;
    private final KnownRestaurants known;

    NearbyCampaignService(FeastCampaignQuery campaigns, NearbyOffers offers, KnownRestaurants known) {
        this.campaigns = campaigns;
        this.offers = offers;
        this.known = known;
    }

    public List<NearbyCampaign> near(@Nullable GeoPoint pin, @Nullable UUID customerId) {
        var live = campaigns.live();
        if (live.isEmpty() || pin == null) {
            return List.of();
        }
        var places = offers.orderablePlaces(pin);
        var dishes = offers.dishesAt(places.values(), customerId);
        var wholeMenus = campaigns.wholeMenuOffers(
            places.values().stream().collect(Collectors.toMap(PublicLocation::businessId, PublicLocation::id)));
        var knownToCustomer = known.of(customerId);
        return live.stream()
            .map(campaign -> campaignWith(campaign, places, dishes, wholeMenus, knownToCustomer))
            .filter(campaign -> campaign.restaurantCount() > 0)
            .toList();
    }

    private static NearbyCampaign campaignWith(
            LiveCampaign campaign, Map<UUID, PublicLocation> places, List<PromotedDish> dishes, List<WholeMenuOffer> wholeMenus,
            Set<UUID> knownToCustomer) {
        var feastDishes = dishes.stream().filter(promoted -> campaign.feastId().equals(promoted.offer().feastId())).toList();
        var feastMenus = wholeMenus.stream()
            .filter(offer -> campaign.feastId().equals(offer.feastId()))
            .map(offer -> new PromotedPlace(places.get(offer.businessId()), offer))
            .toList();
        var restaurants = Stream.concat(
                feastDishes.stream().map(PromotedDish::place), feastMenus.stream().map(PromotedPlace::place))
            .map(PublicLocation::businessId).distinct().count();
        return new NearbyCampaign(
            campaign, (int) restaurants, PromotedDish.recommended(feastDishes, knownToCustomer, MOST_DISHES), feastMenus);
    }
}
