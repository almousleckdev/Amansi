package com.amansi.storefront.interfaces;

import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class NearbyPromotionsIntegrationTests extends PromotionStorefrontSupport {

    private static final String PROMOTIONS = "/promotions";

    private UUID restaurantWithOffer(String name, double latitude, long price, long basisPoints) throws Exception {
        var business = seed.business(name, "ACTIVE");
        alwaysOpen(business, name, latitude);
        publish(business, percentOff(basisPoints, "DISHES", seed.product(business, category, "Plat de " + name, price, "ACTIVE")));
        return business;
    }

    @Test
    void theLargestSavingComesFirstThenTheNearest() throws Exception {
        restaurantWithOffer("Loin", 12.6492, 5000, 2_000);
        restaurantWithOffer("Proche", 12.6400, 5000, 2_000);
        publish(awa, percentOff(3_000, "DISHES", fish));

        nearby(PROMOTIONS)
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.nearby[*].restaurant.name", contains("Chez Awa", "Proche", "Loin")))
            .andExpect(jsonPath("$.nearby[0].name").value("Capitaine braisé"))
            .andExpect(jsonPath("$.nearby[0].price.amountMinorUnits").value(6500))
            .andExpect(jsonPath("$.nearby[0].promotion.price.amountMinorUnits").value(4550))
            .andExpect(jsonPath("$.nearby[0].restaurant.locationId").value(awaLocation.toString()))
            .andExpect(jsonPath("$.lowPrices", hasSize(0)));
    }

    @Test
    void aSavedRestaurantComesFirstForItsCustomerOnly() throws Exception {
        var proche = restaurantWithOffer("Proche", 12.6400, 5000, 1_000);
        publish(awa, percentOff(3_000, "DISHES", fish));
        mockMvc.perform(put("/api/v1/customer/wishlist/" + proche).header("Authorization", customer)).andExpect(status().isNoContent());

        nearbyAs(customer, PROMOTIONS).andExpect(jsonPath("$.nearby[*].restaurant.name", contains("Proche", "Chez Awa")));
        nearby(PROMOTIONS).andExpect(jsonPath("$.nearby[*].restaurant.name", contains("Chez Awa", "Proche")));
    }

    @Test
    void aRestaurantAlreadyOrderedFromComesFirst() throws Exception {
        var proche = restaurantWithOffer("Proche", 12.6400, 5000, 1_000);
        publish(awa, percentOff(3_000, "DISHES", fish));
        var location = jdbc.queryForObject("select id from vendormanagement.location where business_id = ?", UUID.class, proche);
        seed.order(customerId, proche, location, "NDN-0001", "DELIVERED");

        nearbyAs(customer, PROMOTIONS).andExpect(jsonPath("$.nearby[0].restaurant.name").value("Proche"));
    }

    @Test
    void oneRestaurantNeverHasMoreThanTwoDishes() throws Exception {
        publish(awa, percentOff(2_000, "DISHES", fish, rice, soup));

        nearby(PROMOTIONS).andExpect(jsonPath("$.nearby[*].name", contains("Capitaine braisé", "Riz au gras")));
    }

    @Test
    void aGroupPromotionShowsTheDishesOfTheGroup() throws Exception {
        var grills = seed.menuGroup(awa, "Grillades", 1);
        seed.menuGroupProduct(awa, grills, fish);
        publish(awa, percentOff(2_000, "GROUPS", grills));

        nearby(PROMOTIONS).andExpect(jsonPath("$.nearby[*].name", contains("Capitaine braisé")));
    }

    @Test
    void closedFarAndSuspendedRestaurantsAreLeftOut() throws Exception {
        publish(awa, percentOff(2_000, "DISHES", fish));
        seed.setLocationStatus(awaLocation, "CLOSED");
        seed.setBusinessStatus(restaurantWithOffer("Suspendu", 12.6400, 5000, 2_000), "SUSPENDED");
        restaurantWithOffer("Ailleurs", 14.5, 5000, 2_000);

        nearby(PROMOTIONS).andExpect(jsonPath("$.nearby", hasSize(0)));
    }

    @Test
    void lowPricesAppearOnceAnAdminHasSetTheAmount() throws Exception {
        publish(awa, percentOff(2_000, "DISHES", fish, rice));
        nearby(PROMOTIONS).andExpect(jsonPath("$.lowPriceLimit").value(nullValue()));

        seed.lowPriceLimit(2_000);

        nearby(PROMOTIONS)
            .andExpect(jsonPath("$.lowPriceLimit.amountMinorUnits").value(2000))
            .andExpect(jsonPath("$.lowPrices[*].name", contains("Riz au gras")))
            .andExpect(jsonPath("$.nearby[*].name", containsInAnyOrder("Capitaine braisé")));
    }

    @Test
    void withoutAnAddressNothingIsRecommended() throws Exception {
        publish(awa, percentOff(2_000, "DISHES", fish));

        mockMvc.perform(get(STOREFRONT + PROMOTIONS)).andExpect(status().isOk()).andExpect(jsonPath("$.nearby", hasSize(0)));
    }
}
