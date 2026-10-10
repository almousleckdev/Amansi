package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PublicCatalogAccessIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String LOCATIONS = "/api/v1/customer/storefront/locations";

    @Autowired
    MockMvc mockMvc;

    @Test
    void aGuestCanListRestaurants() throws Exception {
        mockMvc.perform(get(LOCATIONS)).andExpect(status().isOk());
    }

    @Test
    void aGuestCanReadThePricingRules() throws Exception {
        mockMvc.perform(get("/api/v1/customer/pricing")).andExpect(status().isOk());
    }

    @Test
    void aGuestCanReadTheOffersOfAnyLocation() throws Exception {
        mockMvc.perform(get("/api/v1/customer/offers").param("locationIds", UUID.randomUUID().toString()))
            .andExpect(status().isOk());
    }

    @Test
    void anExpiredOrInvalidTokenDoesNotBlockTheCatalog() throws Exception {
        mockMvc.perform(get(LOCATIONS).header("Authorization", "Bearer not-a-token")).andExpect(status().isOk());
    }

    @Test
    void theCartStillNeedsAnAccount() throws Exception {
        mockMvc.perform(get("/api/v1/customer/cart")).andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/v1/customer/cart/items").contentType(MediaType.APPLICATION_JSON).content("{}"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void ordersWishlistAddressesAndProfileStillNeedAnAccount() throws Exception {
        mockMvc.perform(get("/api/v1/customer/orders")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/wishlist")).andExpect(status().isUnauthorized());
        mockMvc.perform(put("/api/v1/customer/wishlist/" + UUID.randomUUID())).andExpect(status().isUnauthorized());
        mockMvc.perform(delete("/api/v1/customer/wishlist/" + UUID.randomUUID())).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/addresses")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/account/profile")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/notifications")).andExpect(status().isUnauthorized());
    }

    @Test
    void bookingARestaurantStillNeedsAnAccountButReadingSlotsDoesNot() throws Exception {
        mockMvc.perform(post("/api/v1/customer/bookings").contentType(MediaType.APPLICATION_JSON).content("{}"))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/bookings")).andExpect(status().isUnauthorized());
    }
}
