package com.amansi.storefront.interfaces;

import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class PromotedMenuIntegrationTests extends PromotionStorefrontSupport {

    private static String priceOf(String dish) {
        return "$.uncategorized[?(@.name=='" + dish + "')].price.amountMinorUnits";
    }

    private static String promotionOf(String dish) {
        return "$.uncategorized[?(@.name=='" + dish + "')].promotion";
    }

    private String menu() {
        return "/locations/" + awaLocation + "/menu";
    }

    @Test
    void aDishInPromotionKeepsItsPriceAndAddsThePromotedOne() throws Exception {
        publish(awa, percentOff(2_000, "DISHES", fish));

        nearby(menu())
            .andExpect(status().isOk())
            .andExpect(jsonPath(priceOf("Capitaine braisé")).value(6500))
            .andExpect(jsonPath(promotionOf("Capitaine braisé") + ".price.amountMinorUnits").value(5200))
            .andExpect(jsonPath(promotionOf("Capitaine braisé") + ".kind").value("PERCENTAGE"))
            .andExpect(jsonPath(promotionOf("Capitaine braisé") + ".value").value(2000))
            .andExpect(jsonPath(promotionOf("Riz au gras") + ".price").isEmpty());
    }

    @Test
    void theBestOfTwoPromotionsIsShown() throws Exception {
        publish(awa, percentOff(1_000, "DISHES", fish));
        publish(awa, percentOff(3_000, "DISHES", fish));

        nearby(menu()).andExpect(jsonPath(promotionOf("Capitaine braisé") + ".price.amountMinorUnits").value(4550));
    }

    @Test
    void aPriceThatNeedsALargerOrderIsNotShown() throws Exception {
        var body = percentOff(2_000, "DISHES", fish);
        body.put("minimumOrder", 10_000);
        publish(awa, body);

        nearby(menu()).andExpect(jsonPath(promotionOf("Capitaine braisé") + ".price").isEmpty());
    }

    @Test
    void aPromotionOutsideItsDaysIsNotShownOnTheMenuButIsAnnounced() throws Exception {
        var body = percentOff(2_000, "DISHES", fish);
        body.put("activeDays", List.of(Instant.now().atZone(ZoneOffset.UTC).getDayOfWeek().plus(3).name()));
        publish(awa, body);

        nearby(menu()).andExpect(jsonPath(promotionOf("Capitaine braisé") + ".price").isEmpty());
        mockMvc.perform(get("/api/v1/customer/offers").param("locationIds", awaLocation.toString()))
            .andExpect(jsonPath("$[0].dishPromotions[0].runsNow").value(false));
    }

    @Test
    void anOlderAppReadsARestaurantThatHasDishPromotions() throws Exception {
        publish(awa, percentOff(2_000, "DISHES", fish));
        publish(awa, percentOff(1_000, "MENU"));

        mockMvc.perform(get("/api/v1/customer/offers").param("locationIds", awaLocation.toString()))
            .andExpect(jsonPath("$[0].promotions", hasSize(1)))
            .andExpect(jsonPath("$[0].promotions[0].value").value(1000))
            .andExpect(jsonPath("$[0].dishPromotions", hasSize(1)))
            .andExpect(jsonPath("$[0].dishPromotions[0].value").value(2000))
            .andExpect(jsonPath("$[0].dishPromotions[0].occasion").value("OPENING"))
            .andExpect(jsonPath("$[0].dishPromotions[0].runsNow").value(true));
        mockMvc.perform(get("/api/v1/customer/promotions/active").param("locationId", awaLocation.toString()))
            .andExpect(jsonPath("$", hasSize(1)));
    }

    @Test
    void aPausedPromotionLeavesTheMenu() throws Exception {
        var id = publish(awa, percentOff(2_000, "DISHES", fish));
        jdbc.update("update promotions.promotion set status = 'PAUSED' where id = ?", UUID.fromString(id));

        nearby(menu()).andExpect(jsonPath(promotionOf("Capitaine braisé") + ".price").isEmpty());
    }

    @Test
    void aDishIsNewForFourteenDaysAfterItsFirstPublication() throws Exception {
        seed.publishedAt(fish, Instant.now().minus(Duration.ofDays(13)));
        seed.publishedAt(rice, Instant.now().minus(Duration.ofDays(15)));

        nearby(menu())
            .andExpect(jsonPath("$.uncategorized[?(@.name=='Capitaine braisé')].isNew").value(true))
            .andExpect(jsonPath("$.uncategorized[?(@.name=='Riz au gras')].isNew").value(false));
    }

    @Test
    void theCartSaysWhatTheCustomerSaves() throws Exception {
        publish(awa, percentOff(2_000, "DISHES", fish));

        mockMvc.perform(post("/api/v1/customer/cart/items").header("Authorization", customer)
                .contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("locationId", awaLocation, "productId", fish, "quantity", 2))))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(13000))
            .andExpect(jsonPath("$.savings.amountMinorUnits").value(2600));
    }

    @Test
    void aCartWithoutPromotionSavesNothing() throws Exception {
        mockMvc.perform(post("/api/v1/customer/cart/items").header("Authorization", customer)
                .contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("locationId", awaLocation, "productId", soup, "quantity", 1))))
            .andExpect(jsonPath("$.savings.amountMinorUnits").value(0));
    }
}
