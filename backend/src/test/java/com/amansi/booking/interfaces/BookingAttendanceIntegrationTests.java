package com.amansi.booking.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.jayway.jsonpath.JsonPath;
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
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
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
@Import(MutableClockConfiguration.class)
class BookingAttendanceIntegrationTests extends PostgresRedisIntegrationTest {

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
        customer = UUID.randomUUID();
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

    private void minutesAfterStart(int minutes) {
        goTo(SEVEN.plus(Duration.ofMinutes(minutes)));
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

    private ResultActions clear() throws Exception {
        return send(delete("/api/v1/vendor/bookings/" + booking + "/attendance"), owner, "");
    }

    @Test
    void theTableStaysTakenWhenTheGuestArrives() throws Exception {
        minutesAfterStart(-61);
        act(booking, "arrived").andExpect(jsonPath("$.code").value("BOOKING_TOO_EARLY"));
        minutesAfterStart(-30);
        act(booking, "arrived").andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("ACCEPTED"))
            .andExpect(jsonPath("$.attendance").value("ARRIVED"))
            .andExpect(jsonPath("$.attendanceMarkedAt").value(SEVEN.minus(Duration.ofMinutes(30)).toString()))
            .andExpect(jsonPath("$.tables[*].number", contains(1)));

        act(waitingAt(90), "accept").andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
    }

    private UUID waitingAt(int minutes) {
        return seed.booking(
            UUID.randomUUID(), business, location, SEVEN.plus(Duration.ofMinutes(minutes)), 2, "PENDING");
    }

    @Test
    void theTableIsFreeWhenTheGuestDoesNotCome() throws Exception {
        minutesAfterStart(14);
        act(booking, "no-show").andExpect(jsonPath("$.code").value("BOOKING_TOO_EARLY"));
        minutesAfterStart(15);
        act(booking, "no-show").andExpect(status().isOk()).andExpect(jsonPath("$.attendance").value("NO_SHOW"));

        act(waitingAt(60), "accept").andExpect(status().isOk()).andExpect(jsonPath("$.tables", hasSize(1)));
    }

    @Test
    void theTableIsFreeWhenTheGuestLeavesEarly() throws Exception {
        minutesAfterStart(0);
        act(booking, "left").andExpect(status().isConflict());
        act(booking, "arrived").andExpect(status().isOk());
        minutesAfterStart(45);
        act(booking, "left").andExpect(status().isOk())
            .andExpect(jsonPath("$.leftAt").value(SEVEN.plus(Duration.ofMinutes(45)).toString()));

        act(waitingAt(60), "accept").andExpect(status().isOk());
        send(put("/api/v1/vendor/bookings/" + booking + "/tables"), owner,
            "{\"tableIds\":[\"" + UUID.randomUUID() + "\"]}").andExpect(status().isConflict());
    }

    @Test
    void aCorrectedMistakeTakesTheTableBack() throws Exception {
        minutesAfterStart(20);
        act(booking, "no-show").andExpect(status().isOk());
        act(booking, "arrived").andExpect(status().isOk()).andExpect(jsonPath("$.tables[*].number", contains(1)));
        act(waitingAt(60), "accept").andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));

        act(booking, "no-show");
        clear().andExpect(status().isOk()).andExpect(jsonPath("$.attendance").isEmpty());
        act(waitingAt(30), "accept").andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
    }

    @Test
    void aGuestWhoComesAfterTheTableWasGivenAwayIsRecordedWithoutATable() throws Exception {
        minutesAfterStart(20);
        act(booking, "no-show").andExpect(status().isOk());
        act(waitingAt(30), "accept").andExpect(status().isOk());

        act(booking, "arrived").andExpect(status().isOk())
            .andExpect(jsonPath("$.attendance").value("ARRIVED")).andExpect(jsonPath("$.tables", empty()));
    }

    @Test
    void nothingChangesOnceTheDayIsOver() throws Exception {
        goTo(NOON.plus(Duration.ofHours(12)));

        act(booking, "arrived").andExpect(jsonPath("$.code").value("BOOKING_DAY_OVER"));
        act(booking, "no-show").andExpect(jsonPath("$.code").value("BOOKING_DAY_OVER"));
        clear().andExpect(jsonPath("$.code").value("BOOKING_DAY_OVER"));
    }

    @Test
    void anotherRestaurantNeverTouchesTheBooking() throws Exception {
        minutesAfterStart(20);
        owner = token(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE"), "OWNER"), ActorType.VENDOR_STAFF);

        for (var action : List.of("arrived", "no-show", "left")) {
            act(booking, action).andExpect(status().isNotFound());
        }
        clear().andExpect(status().isNotFound());
    }

    @Test
    void theCustomerStillReadsAStatusTheirAppKnows() throws Exception {
        minutesAfterStart(20);
        act(booking, "no-show").andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/customer/bookings").header("Authorization", token(customer, ActorType.CUSTOMER)))
            .andExpect(jsonPath("$.items[*].status", contains("ACCEPTED")))
            .andExpect(jsonPath("$.items[0].attendance").doesNotExist());
    }
}
