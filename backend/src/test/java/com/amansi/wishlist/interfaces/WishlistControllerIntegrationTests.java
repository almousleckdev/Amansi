package com.amansi.wishlist.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.wishlist.domain.WishlistPolicy;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class WishlistControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String WISHLIST = "/api/v1/customer/wishlist";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired JdbcTemplate jdbc;

    StorefrontSeed seed;
    UUID customerId;
    String customer;
    String otherCustomer;
    UUID chezAwa;
    UUID leJardin;

    private String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        jdbc.update("delete from wishlist.item");
        customerId = UUID.randomUUID();
        customer = bearer(customerId, ActorType.CUSTOMER);
        otherCustomer = bearer(UUID.randomUUID(), ActorType.CUSTOMER);
        chezAwa = seed.business("Chez Awa", "ACTIVE");
        var awaLocation = seed.location(chezAwa, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(awaLocation, chezAwa, "00:00", "23:59");
        leJardin = seed.business("Le Jardin", "ACTIVE");
        var jardinLocation = seed.location(leJardin, "Jardin ACI", 12.6500, -8.0100, "OPEN", 5000);
        seed.hoursEveryDay(jardinLocation, leJardin, "00:00", "23:59");
    }

    private void save(String token, UUID business) throws Exception {
        mockMvc.perform(put(WISHLIST + "/" + business).header("Authorization", token)).andExpect(status().isNoContent());
    }

    @Test
    void everyWishlistRouteNeedsALoggedInCustomer() throws Exception {
        mockMvc.perform(get(WISHLIST)).andExpect(status().isUnauthorized());
        mockMvc.perform(put(WISHLIST + "/" + chezAwa)).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(WISHLIST + "/" + chezAwa)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(WISHLIST).header("Authorization", bearer(UUID.randomUUID(), ActorType.DRIVER)))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void aRestaurantIsNotSavedUntilTheCustomerSavesIt() throws Exception {
        mockMvc.perform(get(WISHLIST + "/" + chezAwa).header("Authorization", customer))
            .andExpect(status().isOk()).andExpect(jsonPath("$.wishlisted").value(false));
        mockMvc.perform(get(WISHLIST).header("Authorization", customer))
            .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(0));
    }

    @Test
    void savingMakesItWishlistedAndListsTheRestaurantWithWhatTheAppNeedsToOpenIt() throws Exception {
        save(customer, chezAwa);

        mockMvc.perform(get(WISHLIST + "/" + chezAwa).header("Authorization", customer))
            .andExpect(jsonPath("$.wishlisted").value(true));
        mockMvc.perform(get(WISHLIST).header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].businessId").value(chezAwa.toString()))
            .andExpect(jsonPath("$.items[0].displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[0].available").value(true))
            .andExpect(jsonPath("$.items[0].locationId").isNotEmpty())
            .andExpect(jsonPath("$.items[0].logoUrl").value("https://img.test/logo.png"))
            .andExpect(jsonPath("$.items[0].address").isNotEmpty());
    }

    @Test
    void savingTwiceKeepsOneEntry() throws Exception {
        save(customer, chezAwa);
        save(customer, chezAwa);

        mockMvc.perform(get(WISHLIST).header("Authorization", customer)).andExpect(jsonPath("$.total").value(1));
    }

    @Test
    void removingTakesItOutAndRemovingAgainIsHarmless() throws Exception {
        save(customer, chezAwa);

        mockMvc.perform(delete(WISHLIST + "/" + chezAwa).header("Authorization", customer)).andExpect(status().isNoContent());
        mockMvc.perform(delete(WISHLIST + "/" + chezAwa).header("Authorization", customer)).andExpect(status().isNoContent());

        mockMvc.perform(get(WISHLIST + "/" + chezAwa).header("Authorization", customer))
            .andExpect(jsonPath("$.wishlisted").value(false));
    }

    @Test
    void theNewestSavedRestaurantComesFirst() throws Exception {
        save(customer, chezAwa);
        Thread.sleep(20);
        save(customer, leJardin);

        mockMvc.perform(get(WISHLIST).header("Authorization", customer))
            .andExpect(jsonPath("$.items[0].displayName").value("Le Jardin"))
            .andExpect(jsonPath("$.items[1].displayName").value("Chez Awa"));
    }

    @Test
    void theListIsPaged() throws Exception {
        save(customer, chezAwa);
        save(customer, leJardin);

        mockMvc.perform(get(WISHLIST + "?page=0&size=1").header("Authorization", customer))
            .andExpect(jsonPath("$.items.length()").value(1))
            .andExpect(jsonPath("$.total").value(2));
        mockMvc.perform(get(WISHLIST + "?page=1&size=1").header("Authorization", customer))
            .andExpect(jsonPath("$.items.length()").value(1));
    }

    @Test
    void eachCustomerOnlySeesAndChangesTheirOwnList() throws Exception {
        save(customer, chezAwa);

        mockMvc.perform(get(WISHLIST).header("Authorization", otherCustomer)).andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(get(WISHLIST + "/" + chezAwa).header("Authorization", otherCustomer))
            .andExpect(jsonPath("$.wishlisted").value(false));
        mockMvc.perform(delete(WISHLIST + "/" + chezAwa).header("Authorization", otherCustomer)).andExpect(status().isNoContent());
        mockMvc.perform(get(WISHLIST + "/" + chezAwa).header("Authorization", customer))
            .andExpect(jsonPath("$.wishlisted").value(true));
    }

    @Test
    void anUnknownRestaurantCannotBeSaved() throws Exception {
        mockMvc.perform(put(WISHLIST + "/" + UUID.randomUUID()).header("Authorization", customer))
            .andExpect(status().isNotFound());
    }

    @Test
    void aRestaurantThatIsNotPublicCannotBeSaved() throws Exception {
        var suspended = seed.business("Closed Down", "SUSPENDED");
        var location = seed.location(suspended, "Old place", 12.6, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(location, suspended, "00:00", "23:59");

        mockMvc.perform(put(WISHLIST + "/" + suspended).header("Authorization", customer)).andExpect(status().isNotFound());
    }

    @Test
    void aSavedRestaurantThatLaterStopsBeingPublicStaysInTheListMarkedUnavailable() throws Exception {
        save(customer, chezAwa);
        seed.setBusinessStatus(chezAwa, "SUSPENDED");

        mockMvc.perform(get(WISHLIST).header("Authorization", customer))
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].available").value(false))
            .andExpect(jsonPath("$.items[0].displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[0].locationId").doesNotExist());
    }

    @Test
    void theListHasALimitAndSaysSoWhenItIsFull() throws Exception {
        for (int i = 0; i < WishlistPolicy.MAX_ITEMS; i++) {
            jdbc.update("insert into wishlist.item (customer_id, business_id, created_at) values (?, ?, now())",
                customerId, UUID.randomUUID());
        }

        mockMvc.perform(put(WISHLIST + "/" + chezAwa).header("Authorization", customer))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("WISHLIST_FULL"));
    }

    @Test
    void theDistanceIsGivenWhenThePhoneSharesItsPosition() throws Exception {
        save(customer, chezAwa);

        mockMvc.perform(get(WISHLIST + "?lat=12.6392&lng=-8.0029").header("Authorization", customer))
            .andExpect(jsonPath("$.items[0].distanceMeters").isNumber());
    }
}
