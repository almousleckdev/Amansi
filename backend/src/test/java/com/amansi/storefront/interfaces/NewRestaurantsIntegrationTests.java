package com.amansi.storefront.interfaces;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class NewRestaurantsIntegrationTests extends PromotionStorefrontSupport {

    private static final String NEW = "/new-restaurants";

    private UUID approved(String name, double latitude, int daysAgo) {
        var business = seed.business(name, "ACTIVE");
        alwaysOpen(business, name, latitude);
        seed.approvedAt(business, Instant.now().minus(Duration.ofDays(daysAgo)));
        return business;
    }

    private UUID businessCategory(String name) {
        var id = UUID.randomUUID();
        jdbc.update(
            "insert into platformadmin.category (id, name, slug, display_order, status, created_at, updated_at) values (?, ?, ?, 1, 'ACTIVE', now(), now())",
            id, name, name.toLowerCase() + "-" + id);
        return id;
    }

    @Test
    void aRestaurantIsNewForThirtyDaysAfterItsApproval() throws Exception {
        approved("Hier", 12.6400, 1);
        approved("Presque fini", 12.6410, 29);
        approved("Fini", 12.6420, 31);

        nearby(NEW)
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[*].location.business.displayName", contains("Hier", "Presque fini")))
            .andExpect(jsonPath("$[0].location.newSince").exists())
            .andExpect(jsonPath("$[0].reason").value("VERY_CLOSE"));
        nearby("/locations").andExpect(jsonPath("$.items[?(@.business.displayName=='Fini')].newSince").value(hasItem((Object) null)));
    }

    @Test
    void aRestaurantWithoutAnApprovalDateIsNotNew() throws Exception {
        nearby(NEW).andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void aFartherRestaurantOnlySaysThatItDelivers() throws Exception {
        approved("Plus loin", 12.6632, 3);

        nearby(NEW).andExpect(jsonPath("$[0].reason").value("DELIVERS"));
    }

    @Test
    void theKitchenACustomerLikesIsNamedOnlyForThatCustomer() throws Exception {
        var malian = businessCategory("Malien");
        seed.linkCategory(awa, malian);
        seed.linkCategory(approved("Fanta", 12.6400, 2), malian);
        mockMvc.perform(put("/api/v1/customer/wishlist/" + awa).header("Authorization", customer)).andExpect(status().isNoContent());

        nearbyAs(customer, NEW)
            .andExpect(jsonPath("$[0].reason").value("LIKED_CATEGORY"))
            .andExpect(jsonPath("$[0].category").value("Malien"));
        nearby(NEW).andExpect(jsonPath("$[0].reason").value("VERY_CLOSE"));
    }

    @Test
    void aClosedNewRestaurantWaitsUntilItOpens() throws Exception {
        var business = approved("Fermé", 12.6400, 2);
        jdbc.update("update vendormanagement.location set status = 'CLOSED' where business_id = ?", business);

        nearby(NEW).andExpect(jsonPath("$", hasSize(0)));
    }
}
