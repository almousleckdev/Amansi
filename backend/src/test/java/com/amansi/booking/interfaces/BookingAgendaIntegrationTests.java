package com.amansi.booking.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(MutableClockConfiguration.class)
class BookingAgendaIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant NOON =
        MutableClockConfiguration.START.truncatedTo(ChronoUnit.DAYS).plus(Duration.ofHours(12));
    private static final Instant SEVEN = NOON.plus(Duration.ofHours(7));

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Autowired
    MutableClock clock;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID customer;
    UUID booking;
    String owner;

    @BeforeEach
    void anAcceptedBookingAtTheOnlyTable() throws Exception {
        goTo(NOON);
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "23:00");
        owner = token(seed.staffAccount(business, "OWNER"), ActorType.VENDOR_STAFF);
        customer = seed.customer("Aminata Diallo");
        send(post("/api/v1/vendor/locations/" + location + "/tables/start"), owner,
            "{\"tablesOfTwo\":1,\"tablesOfFour\":0,\"tablesOfEight\":0}").andExpect(status().isCreated());
        booking = accepted(customer, SEVEN);
    }

    private UUID accepted(UUID guest, Instant startsAt) throws Exception {
        var id = seed.booking(guest, business, location, startsAt, 2, "PENDING");
        act(id, "accept").andExpect(status().isOk());
        return id;
    }

    private void goTo(Instant moment) {
        clock.advance(Duration.between(clock.instant(), moment));
    }

    private String token(UUID account, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(account, type, TokenPurpose.ACCESS, Duration.ofDays(1));
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, String body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private ResultActions act(UUID id, String action) throws Exception {
        return send(post("/api/v1/vendor/bookings/" + id + "/" + action), owner, "");
    }

    private ResultActions agenda(String date) throws Exception {
        return mockMvc.perform(get("/api/v1/vendor/bookings/agenda").param("locationId", location.toString())
            .param("date", date).header("Authorization", owner));
    }

    private String day(int daysAhead) {
        return NOON.atZone(ZoneOffset.UTC).toLocalDate().plusDays(daysAhead).toString();
    }

    @Test
    void aDayListsItsAcceptedBookingsInOrderWithTablesAndClient() throws Exception {
        var earlier = accepted(UUID.randomUUID(), SEVEN.minus(Duration.ofHours(4)));
        accepted(UUID.randomUUID(), SEVEN.plus(Duration.ofDays(2)));
        seed.booking(UUID.randomUUID(), business, location, SEVEN, 2, "PENDING");
        seed.booking(UUID.randomUUID(), business, location, SEVEN, 2, "CANCELLED");

        agenda(day(0)).andExpect(status().isOk())
            .andExpect(jsonPath("$.date").value(day(0)))
            .andExpect(jsonPath("$.seats").value(2))
            .andExpect(jsonPath("$.tables").value(1))
            .andExpect(jsonPath("$.bookedDays", contains(day(0), day(2))))
            .andExpect(jsonPath("$.bookings[*].id", contains(earlier.toString(), booking.toString())))
            .andExpect(jsonPath("$.bookings[1].tables[*].number", contains(1)))
            .andExpect(jsonPath("$.bookings[1].customer.name").value("Aminata Diallo"));
        agenda(day(1)).andExpect(jsonPath("$.bookings", empty()));
    }

    @Test
    void eachBookingSaysWhatCanBeRecordedNow() throws Exception {
        agenda(day(0)).andExpect(jsonPath("$.bookings[0].attendanceActions", empty()));

        goTo(SEVEN.minus(Duration.ofMinutes(60)));
        agenda(day(0)).andExpect(jsonPath("$.bookings[0].attendanceActions", contains("ARRIVED")));

        goTo(SEVEN.plus(Duration.ofMinutes(15)));
        agenda(day(0)).andExpect(jsonPath("$.bookings[0].attendanceActions", contains("ARRIVED", "NO_SHOW")));

        act(booking, "arrived").andExpect(jsonPath("$.attendanceActions", contains("LEFT", "CLEAR")));
        act(booking, "left").andExpect(jsonPath("$.attendanceActions", contains("CLEAR")));

        goTo(NOON.plus(Duration.ofHours(12)));
        agenda(day(0)).andExpect(jsonPath("$.bookings[0].attendanceActions", empty()));
    }

    @Test
    void aGuestRecordedAsAbsentCanStillArrive() throws Exception {
        goTo(SEVEN.plus(Duration.ofMinutes(20)));

        act(booking, "no-show").andExpect(jsonPath("$.attendanceActions", contains("ARRIVED", "CLEAR")));
    }

    @Test
    void anotherRestaurantNeverReadsTheAgenda() throws Exception {
        owner = token(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE"), "OWNER"), ActorType.VENDOR_STAFF);

        agenda(day(0)).andExpect(status().isNotFound());
    }
}
