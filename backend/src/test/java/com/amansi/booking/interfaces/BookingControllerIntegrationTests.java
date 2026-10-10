package com.amansi.booking.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class BookingControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant NOW = Instant.parse("2026-10-04T10:00:00Z");

    @TestConfiguration
    static class FixedClock {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOW, ZoneOffset.UTC);
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID riz;
    UUID large;
    String awa;
    String moussa;
    String ownerToken;

    private String customerToken() {
        return "Bearer " + tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private String vendorToken(UUID staffAccountId) {
        return "Bearer " + tokenService.issueAccessToken(
            staffAccountId, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        seed.bookingCapacity(location, 10);
        var category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        large = seed.option(business, seed.optionGroup(business, riz, "Size", true, 1, 1, 1), "Large", 500, 1);
        awa = customerToken();
        moussa = customerToken();
        ownerToken = vendorToken(seed.staffAccount(business, "OWNER"));
    }

    private String bookingJson(int hour, int partySize, String items) {
        return """
            {"locationId":"%s","date":"2026-10-10","time":"%02d:00","partySize":%d,"occasion":"BIRTHDAY",
             "note":"Un gâteau","contactPhone":"+22370000001","items":%s}
            """.formatted(location, hour, partySize, items);
    }

    private ResultActions create(String token, String body) throws Exception {
        return mockMvc.perform(post("/api/v1/customer/bookings")
            .header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private String createdId(String token, String body) throws Exception {
        var response = create(token, body).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        return com.jayway.jsonpath.JsonPath.read(response, "$.id");
    }

    @Test
    void bookingEndpointsRequireACustomerToken() throws Exception {
        mockMvc.perform(get("/api/v1/customer/bookings")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/bookings").header("Authorization", ownerToken))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void theSlotsOfADayCanBeReadWithoutLoggingIn() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
                .param("date", "2026-10-10").param("partySize", "2"))
            .andExpect(status().isOk());
    }

    @Test
    void theSlotsOfADayAreListedWithTheirAvailability() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
                .param("date", "2026-10-10").param("partySize", "4").header("Authorization", awa))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(14)))
            .andExpect(jsonPath("$[0].startsAt").value("2026-10-10T08:00:00Z"))
            .andExpect(jsonPath("$[0].available").value(true))
            .andExpect(jsonPath("$[0].remainingSeats").value(10));
    }

    @Test
    void anInvalidPartySizeForSlotsIsRefused() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
                .param("date", "2026-10-10").param("partySize", "0").header("Authorization", awa))
            .andExpect(status().isUnprocessableContent());
    }

    @Test
    void aBookingIsCreatedPendingWithItsPreOrderedDishes() throws Exception {
        var items = """
            [{"productId":"%s","optionIds":["%s"],"quantity":2}]""".formatted(riz, large);

        create(awa, bookingJson(19, 4, items))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("PENDING"))
            .andExpect(jsonPath("$.partySize").value(4))
            .andExpect(jsonPath("$.occasion").value("BIRTHDAY"))
            .andExpect(jsonPath("$.startsAt").value("2026-10-10T19:00:00Z"))
            .andExpect(jsonPath("$.locationName").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.businessDisplayName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[0].productName").value("Riz gras"))
            .andExpect(jsonPath("$.items[0].options[0].name").value("Large"))
            .andExpect(jsonPath("$.items[0].unitPrice.amountMinorUnits").value(3000))
            .andExpect(jsonPath("$.estimatedTotal.amountMinorUnits").value(6000));
    }

    @Test
    void aBookingWithoutDishesIsFine() throws Exception {
        create(awa, bookingJson(19, 2, "[]"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.items", hasSize(0)))
            .andExpect(jsonPath("$.estimatedTotal.amountMinorUnits").value(0));
    }

    @Test
    void businessRuleRefusalsAre422AndDuplicatesAre409() throws Exception {
        create(awa, bookingJson(23, 2, "[]"))
            .andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
        create(awa, bookingJson(19, 2, "[{\"productId\":\"" + riz + "\",\"optionIds\":[],\"quantity\":1}]"))
            .andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_INVALID_OPTIONS"));
        create(awa, bookingJson(19, 2, "[]")).andExpect(status().isCreated());
        create(awa, bookingJson(19, 3, "[]"))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("BOOKING_ALREADY_BOOKED"));
    }

    @Test
    void malformedRequestsAreBadRequests() throws Exception {
        create(awa, "{}").andExpect(status().isBadRequest());
        create(awa, bookingJson(19, 2, "[]").replace("+22370000001", "not-a-phone")).andExpect(status().isBadRequest());
        create(awa, bookingJson(19, 2, "[]").replace("BIRTHDAY", "PARTY")).andExpect(status().isBadRequest());
    }

    @Test
    void aCustomerListsReadsAndCancelsOnlyTheirOwnBookings() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));

        mockMvc.perform(get("/api/v1/customer/bookings").header("Authorization", awa))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].id").value(id));
        mockMvc.perform(get("/api/v1/customer/bookings").header("Authorization", moussa))
            .andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(get("/api/v1/customer/bookings/" + id).header("Authorization", moussa))
            .andExpect(status().isNotFound());
        cancel(moussa, id, "Imprévu").andExpect(status().isNotFound());
        cancel(awa, id, "Imprévu")
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.reason").value("Imprévu"));
        cancel(awa, id, "Imprévu").andExpect(status().isConflict());
    }

    private ResultActions cancel(String token, String id, String reason) throws Exception {
        return mockMvc.perform(post("/api/v1/customer/bookings/" + id + "/cancel")
            .header("Authorization", token).contentType(MediaType.APPLICATION_JSON)
            .content("{\"reason\":\"" + reason + "\"}"));
    }

    private ResultActions revise(String token, String id, String body) throws Exception {
        return mockMvc.perform(put("/api/v1/customer/bookings/" + id)
            .header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private String revisionJson(int hour, int partySize, String items) {
        return """
            {"date":"2026-10-10","time":"%02d:00","partySize":%d,"occasion":"ANNIVERSARY",
             "note":"Près de la fenêtre","contactPhone":"+22370000002","items":%s}
            """.formatted(hour, partySize, items);
    }

    @Test
    void cancellingNeedsAReason() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));

        mockMvc.perform(post("/api/v1/customer/bookings/" + id + "/cancel").header("Authorization", awa))
            .andExpect(status().isBadRequest());
        mockMvc.perform(post("/api/v1/customer/bookings/" + id + "/cancel")
                .header("Authorization", awa).contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"  \"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(jsonPath("$.status").value("PENDING"));
    }

    @Test
    void aCustomerRevisesTheirBookingAndSeesTheNewDetails() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));
        var dishes = "[{\"productId\":\"%s\",\"optionIds\":[\"%s\"],\"quantity\":2}]".formatted(riz, large);

        revise(awa, id, revisionJson(20, 6, dishes))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(id))
            .andExpect(jsonPath("$.startsAt").value("2026-10-10T20:00:00Z"))
            .andExpect(jsonPath("$.partySize").value(6))
            .andExpect(jsonPath("$.occasion").value("ANNIVERSARY"))
            .andExpect(jsonPath("$.note").value("Près de la fenêtre"))
            .andExpect(jsonPath("$.status").value("PENDING"))
            .andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].quantity").value(2))
            .andExpect(jsonPath("$.estimatedTotal.amountMinorUnits").value(6000));
        mockMvc.perform(get("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(jsonPath("$.partySize").value(6));
    }

    @Test
    void revisingIsRefusedForAnotherCustomerAndForMalformedOrRuleBreakingRequests() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));

        revise(moussa, id, revisionJson(20, 2, "[]")).andExpect(status().isNotFound());
        revise(awa, id, "{}").andExpect(status().isBadRequest());
        revise(awa, id, revisionJson(20, 2, "[]").replace("+22370000002", "not-a-phone")).andExpect(status().isBadRequest());
        revise(awa, id, revisionJson(23, 2, "[]"))
            .andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
        mockMvc.perform(put("/api/v1/customer/bookings/" + id).contentType(MediaType.APPLICATION_JSON)
                .content(revisionJson(20, 2, "[]")))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void aCancelledBookingCannotBeRevised() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));
        cancel(awa, id, "Imprévu").andExpect(status().isOk());

        revise(awa, id, revisionJson(20, 2, "[]")).andExpect(status().isConflict());
    }

    @Test
    void theListCanBeFilteredByRestaurantLocation() throws Exception {
        createdId(awa, bookingJson(19, 2, "[]"));

        mockMvc.perform(get("/api/v1/customer/bookings").param("locationId", location.toString()).header("Authorization", awa))
            .andExpect(jsonPath("$.total").value(1));
        mockMvc.perform(get("/api/v1/customer/bookings").param("locationId", UUID.randomUUID().toString()).header("Authorization", awa))
            .andExpect(jsonPath("$.total").value(0));
    }

    @Test
    void theRestaurantAnswersAndTheCustomerSeesTheOutcome() throws Exception {
        var id = createdId(awa, bookingJson(19, 4, "[]"));

        mockMvc.perform(get("/api/v1/vendor/bookings").header("Authorization", ownerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].contactPhone").value("+22370000001"));
        mockMvc.perform(get("/api/v1/vendor/bookings/counts").header("Authorization", ownerToken))
            .andExpect(jsonPath("$.REQUESTS").value(1))
            .andExpect(jsonPath("$.UPCOMING").value(0))
            .andExpect(jsonPath("$.HISTORY").value(0));
        mockMvc.perform(post("/api/v1/vendor/bookings/" + id + "/accept").header("Authorization", ownerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("ACCEPTED"));
        mockMvc.perform(get("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(jsonPath("$.status").value("ACCEPTED"));
        mockMvc.perform(post("/api/v1/vendor/bookings/" + id + "/cancel")
                .header("Authorization", ownerToken).contentType(MediaType.APPLICATION_JSON)
                .content("{\"reason\":\"Fermeture exceptionnelle\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.reason").value("Fermeture exceptionnelle"));
    }

    @Test
    void decliningRequiresAReason() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));

        mockMvc.perform(post("/api/v1/vendor/bookings/" + id + "/decline")
                .header("Authorization", ownerToken).contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\" \"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(post("/api/v1/vendor/bookings/" + id + "/decline")
                .header("Authorization", ownerToken).contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"Complet\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("DECLINED"))
            .andExpect(jsonPath("$.reason").value("Complet"));
        mockMvc.perform(get("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(jsonPath("$.reason").value("Complet"));
    }

    @Test
    void anotherRestaurantCannotSeeOrAnswerTheBooking() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));
        var other = seed.business("Chez Bakary", "ACTIVE");
        var otherToken = vendorToken(seed.staffAccount(other, "OWNER"));

        mockMvc.perform(get("/api/v1/vendor/bookings").header("Authorization", otherToken))
            .andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(get("/api/v1/vendor/bookings/" + id).header("Authorization", otherToken))
            .andExpect(status().isNotFound());
        mockMvc.perform(post("/api/v1/vendor/bookings/" + id + "/accept").header("Authorization", otherToken))
            .andExpect(status().isNotFound());
        assertThat(seed.bookingStatus(UUID.fromString(id))).isEqualTo("PENDING");
    }

    @Test
    void aCustomerTokenCannotUseTheVendorBookingApi() throws Exception {
        mockMvc.perform(get("/api/v1/vendor/bookings").header("Authorization", awa))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void theRestaurantSetsItsSeatingCapacity() throws Exception {
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                .put("/api/v1/vendor/locations/" + location + "/booking-capacity")
                .header("Authorization", ownerToken).contentType(MediaType.APPLICATION_JSON)
                .content("{\"capacityPerSlot\":25}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.bookingCapacityPerSlot").value(25));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
                .param("date", "2026-10-10").param("partySize", "2").header("Authorization", awa))
            .andExpect(jsonPath("$[0].remainingSeats").value(25));
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                .put("/api/v1/vendor/locations/" + location + "/booking-capacity")
                .header("Authorization", ownerToken).contentType(MediaType.APPLICATION_JSON)
                .content("{\"capacityPerSlot\":501}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void theSlotsCanIgnoreTheCustomersOwnBookingWhileTheyEditIt() throws Exception {
        var id = createdId(awa, bookingJson(19, 8, "[]"));
        seed.setBookingStatus(java.util.UUID.fromString(id), "ACCEPTED");

        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
                .param("date", "2026-10-10").param("partySize", "8").header("Authorization", awa))
            .andExpect(jsonPath("$[11].remainingSeats").value(2))
            .andExpect(jsonPath("$[11].available").value(false));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
                .param("date", "2026-10-10").param("partySize", "8").param("excludingBookingId", id)
                .header("Authorization", awa))
            .andExpect(jsonPath("$[11].remainingSeats").value(10))
            .andExpect(jsonPath("$[11].available").value(true));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
                .param("date", "2026-10-10").param("partySize", "8").param("excludingBookingId", id)
                .header("Authorization", moussa))
            .andExpect(status().isNotFound());
    }

    @Test
    void aCustomerDeletesAFinishedBookingAndItDisappearsFromTheirList() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));
        cancel(awa, id, "Imprévu").andExpect(status().isOk());

        mockMvc.perform(delete("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/v1/customer/bookings").header("Authorization", awa))
            .andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(get("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(status().isNotFound());
    }

    @Test
    void anOpenBookingCannotBeDeletedAndAStrangerGetsNotFound() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));

        mockMvc.perform(delete("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(status().isConflict());
        mockMvc.perform(delete("/api/v1/customer/bookings/" + id).header("Authorization", moussa))
            .andExpect(status().isNotFound());
        mockMvc.perform(delete("/api/v1/customer/bookings/" + id))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void theRestaurantStillSeesABookingTheCustomerDeleted() throws Exception {
        var id = createdId(awa, bookingJson(19, 2, "[]"));
        cancel(awa, id, "Imprévu").andExpect(status().isOk());
        mockMvc.perform(delete("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/v1/vendor/bookings/" + id).header("Authorization", ownerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.reason").value("Imprévu"));
    }

    @Test
    void bothSidesSeeTheImageOfAPreOrderedDish() throws Exception {
        seed.image(business, riz, "https://img.test/riz.png", 0);
        var dishes = "[{\"productId\":\"%s\",\"optionIds\":[\"%s\"],\"quantity\":1}]".formatted(riz, large);
        var id = createdId(awa, bookingJson(19, 2, dishes));

        mockMvc.perform(get("/api/v1/customer/bookings/" + id).header("Authorization", awa))
            .andExpect(jsonPath("$.items[0].imageUrl").value("https://img.test/riz.png"));
        mockMvc.perform(get("/api/v1/vendor/bookings/" + id).header("Authorization", ownerToken))
            .andExpect(jsonPath("$.items[0].imageUrl").value("https://img.test/riz.png"));
    }
}
