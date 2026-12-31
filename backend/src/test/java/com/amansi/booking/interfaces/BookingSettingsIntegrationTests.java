package com.amansi.booking.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.jayway.jsonpath.JsonPath;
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
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class BookingSettingsIntegrationTests extends PostgresRedisIntegrationTest {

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
    String awa;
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
        awa = customerToken();
        ownerToken = vendorToken(seed.staffAccount(business, "OWNER"));
    }

    private String settingsUrl() {
        return "/api/v1/vendor/locations/" + location + "/booking-settings";
    }

    private static String settings(int visitMinutes, int minNoticeHours, int largestParty, String closedDays) {
        return """
            {"acceptsBookings":true,"visitMinutes":%d,"minNoticeHours":%d,"largestParty":%d,"closedDays":%s}
            """.formatted(visitMinutes, minNoticeHours, largestParty, closedDays);
    }

    private ResultActions save(String token, String body) throws Exception {
        return mockMvc.perform(put(settingsUrl())
            .header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private ResultActions slots(String date, int partySize) throws Exception {
        return mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
            .param("date", date).param("partySize", String.valueOf(partySize)));
    }

    private ResultActions book(String date, String time, int partySize) throws Exception {
        return mockMvc.perform(post("/api/v1/customer/bookings")
            .header("Authorization", awa).contentType(MediaType.APPLICATION_JSON).content("""
                {"locationId":"%s","date":"%s","time":"%s","partySize":%d,"occasion":"DINNER",
                 "contactPhone":"+22370000001","items":[]}
                """.formatted(location, date, time, partySize)));
    }

    @Test
    void aLocationStartsWithTheUsualSettings() throws Exception {
        mockMvc.perform(get(settingsUrl()).header("Authorization", ownerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.acceptsBookings").value(true))
            .andExpect(jsonPath("$.visitMinutes").value(120))
            .andExpect(jsonPath("$.minNoticeHours").value(2))
            .andExpect(jsonPath("$.largestParty").value(20))
            .andExpect(jsonPath("$.closedDays", empty()));
    }

    @Test
    void theSavedSettingsAreReadBackAndReplaceTheEarlierOnes() throws Exception {
        save(ownerToken, settings(90, 5, 8, "[\"2026-10-20\",\"2026-10-12\"]")).andExpect(status().isOk())
            .andExpect(jsonPath("$.visitMinutes").value(90));
        save(ownerToken, settings(180, 24, 6, "[\"2026-10-12\"]")).andExpect(status().isOk());

        mockMvc.perform(get(settingsUrl()).header("Authorization", ownerToken))
            .andExpect(jsonPath("$.visitMinutes").value(180))
            .andExpect(jsonPath("$.minNoticeHours").value(24))
            .andExpect(jsonPath("$.largestParty").value(6))
            .andExpect(jsonPath("$.closedDays", contains("2026-10-12")));
    }

    @Test
    void settingsOutsideTheLimitsAreRefused() throws Exception {
        for (var refused : List.of(
                settings(45, 2, 20, "[]"), settings(100, 2, 20, "[]"), settings(270, 2, 20, "[]"),
                settings(120, 1, 20, "[]"), settings(120, 49, 20, "[]"), settings(120, 2, 0, "[]"),
                settings(120, 2, 21, "[]"), settings(120, 2, 20, "[\"2027-10-05\"]"))) {
            save(ownerToken, refused).andExpect(status().isBadRequest());
        }
        save(ownerToken, settings(120, 2, 20, "[\"2027-10-04\"]")).andExpect(status().isOk());
    }

    @Test
    void aDayAlreadyPassedIsDropped() throws Exception {
        save(ownerToken, settings(120, 2, 20, "[\"2026-10-03\",\"2026-10-04\"]"))
            .andExpect(jsonPath("$.closedDays", contains("2026-10-04")));
    }

    @Test
    void onlyThoseWhoManageTheLocationChangeItsSettings() throws Exception {
        var staffToken = vendorToken(seed.staffAccount(business, "STAFF"));
        var stranger = vendorToken(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE"), "OWNER"));

        save(staffToken, settings(90, 2, 20, "[]")).andExpect(status().isForbidden());
        save(stranger, settings(90, 2, 20, "[]")).andExpect(status().isNotFound());
        mockMvc.perform(get(settingsUrl()).header("Authorization", stranger)).andExpect(status().isNotFound());
        mockMvc.perform(get(settingsUrl()).header("Authorization", awa)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(settingsUrl()).header("Authorization", ownerToken))
            .andExpect(jsonPath("$.visitMinutes").value(120));
    }

    @Test
    void aShorterVisitFreesTheSeatsEarlier() throws Exception {
        save(ownerToken, settings(60, 2, 20, "[]")).andExpect(status().isOk());
        var id = UUID.fromString(JsonPath.read(
            book("2026-10-10", "19:00", 10).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString(),
            "$.id"));
        seed.setBookingStatus(id, "ACCEPTED");

        book("2026-10-10", "19:30", 2).andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
        book("2026-10-10", "20:00", 2).andExpect(status().isCreated());
    }

    @Test
    void changingTheVisitDoesNotMoveBookingsAlreadyMade() throws Exception {
        seed.booking(UUID.randomUUID(), business, location, Instant.parse("2026-10-10T19:00:00Z"), 10, "ACCEPTED");
        save(ownerToken, settings(60, 2, 20, "[]")).andExpect(status().isOk());

        book("2026-10-10", "20:30", 2).andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
        book("2026-10-10", "21:00", 2).andExpect(status().isCreated());
    }

    @Test
    void theNoticeAndTheLargestPartyOfTheRestaurantApply() throws Exception {
        save(ownerToken, settings(120, 24, 6, "[]")).andExpect(status().isOk());

        book("2026-10-05", "09:30", 2).andExpect(jsonPath("$.code").value("BOOKING_TOO_SOON"));
        book("2026-10-05", "10:00", 2).andExpect(status().isCreated());
        book("2026-10-10", "19:00", 7).andExpect(jsonPath("$.code").value("BOOKING_PARTY_SIZE"));
        slots("2026-10-10", 7).andExpect(jsonPath("$.code").value("BOOKING_PARTY_SIZE"));
    }

    @Test
    void aClosedDayTakesNoNewBookingAndKeepsTheAcceptedOnes() throws Exception {
        var accepted = seed.booking(
            UUID.randomUUID(), business, location, Instant.parse("2026-10-10T19:00:00Z"), 4, "ACCEPTED");
        save(ownerToken, settings(120, 2, 20, "[\"2026-10-10\"]")).andExpect(status().isOk());

        slots("2026-10-10", 2).andExpect(status().isOk()).andExpect(jsonPath("$", empty()));
        book("2026-10-10", "19:00", 2).andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
        book("2026-10-11", "19:00", 2).andExpect(status().isCreated());
        assertThat(seed.bookingStatus(accepted)).isEqualTo("ACCEPTED");
    }

    @Test
    void aClosedDayIncludesItsHoursAfterMidnight() throws Exception {
        location = seed.location(business, "Awa Nuit", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "18:00", "03:00");
        seed.bookingCapacity(location, 10);
        save(ownerToken, settings(120, 2, 20, "[\"2026-10-10\"]")).andExpect(status().isOk());

        book("2026-10-10", "01:00", 2).andExpect(status().isCreated());
        book("2026-10-11", "01:00", 2).andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
        book("2026-10-11", "19:00", 2).andExpect(status().isCreated());
    }

    @Test
    void aBookingStartsOnTheHourOrTheHalfHourAndAnHourBeforeClosing() throws Exception {
        slots("2026-10-10", 2)
            .andExpect(jsonPath("$[*].startsAt", hasItem("2026-10-10T19:30:00Z")))
            .andExpect(jsonPath("$[*].startsAt", hasItem("2026-10-10T21:00:00Z")))
            .andExpect(jsonPath("$[*].startsAt", not(hasItem("2026-10-10T21:30:00Z"))));
        book("2026-10-10", "19:30", 2).andExpect(status().isCreated());
        book("2026-10-10", "19:15", 2).andExpect(status().isUnprocessableContent());
        book("2026-10-10", "21:30", 2).andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
    }
}
