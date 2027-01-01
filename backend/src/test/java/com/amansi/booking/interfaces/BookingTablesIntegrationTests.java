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
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class BookingTablesIntegrationTests extends PostgresRedisIntegrationTest {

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

    private String tablesUrl() {
        return "/api/v1/vendor/locations/" + location + "/tables";
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, String body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token)
            .contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private static String table(int number, int seats, String area) {
        return "{\"number\":%d,\"seats\":%d,\"area\":\"%s\"}".formatted(number, seats, area);
    }

    private ResultActions start(int ofTwo, int ofFour, int ofEight) throws Exception {
        return send(post(tablesUrl() + "/start"), ownerToken,
            "{\"tablesOfTwo\":%d,\"tablesOfFour\":%d,\"tablesOfEight\":%d}".formatted(ofTwo, ofFour, ofEight));
    }

    private List<String> tableIds() throws Exception {
        return JsonPath.read(mockMvc.perform(get(tablesUrl()).header("Authorization", ownerToken))
            .andReturn().getResponse().getContentAsString(), "$[*].id");
    }

    private ResultActions book(String time, int partySize) throws Exception {
        return send(post("/api/v1/customer/bookings"), customerToken(), bookingBody(time, partySize));
    }

    private String bookingBody(String time, int partySize) {
        return """
            {"locationId":"%s","date":"2026-10-10","time":"%s","partySize":%d,"occasion":"DINNER",
             "contactPhone":"+22370000001","items":[]}
            """.formatted(location, time, partySize);
    }

    private String booked(String time, int partySize) throws Exception {
        return JsonPath.read(book(time, partySize).andExpect(status().isCreated())
            .andReturn().getResponse().getContentAsString(), "$.id");
    }

    private ResultActions accept(String bookingId) throws Exception {
        return mockMvc.perform(post("/api/v1/vendor/bookings/" + bookingId + "/accept").header("Authorization", ownerToken));
    }

    private ResultActions acceptAt(String bookingId, String... tables) throws Exception {
        return send(post("/api/v1/vendor/bookings/" + bookingId + "/accept"), ownerToken, tablesJson(tables));
    }

    private static String tablesJson(String... tables) {
        return "{\"tableIds\":[\"" + String.join("\",\"", tables) + "\"]}";
    }

    private ResultActions slot(String time, int partySize) throws Exception {
        return mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-slots")
            .param("date", "2026-10-10").param("partySize", String.valueOf(partySize)));
    }

    private static String availabilityAt(String time) {
        return "$[?(@.startsAt=='2026-10-10T" + time + ":00Z')].available";
    }

    @Test
    void theGuidedStartCreatesNumberedTablesOnce() throws Exception {
        start(2, 1, 1).andExpect(status().isCreated())
            .andExpect(jsonPath("$[*].number", contains(1, 2, 3, 4)))
            .andExpect(jsonPath("$[*].seats", contains(2, 2, 4, 8)));
        start(1, 0, 0).andExpect(status().isConflict());
        mockMvc.perform(get(tablesUrl()).header("Authorization", ownerToken)).andExpect(jsonPath("$", hasSize(4)));
    }

    @Test
    void aGuidedStartNeedsAReasonableNumberOfTables() throws Exception {
        start(0, 0, 0).andExpect(status().isBadRequest());
        start(-1, 2, 0).andExpect(status().isBadRequest());
        start(150, 50, 1).andExpect(status().isBadRequest());
    }

    @Test
    void aTableIsAddedChangedAndItsNumberIsUnique() throws Exception {
        send(post(tablesUrl()), ownerToken, table(5, 6, " Terrasse ")).andExpect(status().isCreated())
            .andExpect(jsonPath("$.area").value("Terrasse")).andExpect(jsonPath("$.active").value(true));
        send(post(tablesUrl()), ownerToken, table(5, 2, "")).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_NUMBER_TAKEN"));
        send(post(tablesUrl()), ownerToken, table(6, 21, "")).andExpect(status().isBadRequest());
        send(post(tablesUrl()), ownerToken, table(0, 2, "")).andExpect(status().isBadRequest());
        send(put(tablesUrl() + "/" + tableIds().getFirst()), ownerToken, table(7, 4, "")).andExpect(status().isOk())
            .andExpect(jsonPath("$.number").value(7)).andExpect(jsonPath("$.area").doesNotExist());
    }

    @Test
    void theNumberOfASwitchedOffTableCanBeUsedAgain() throws Exception {
        start(1, 0, 0);
        var first = tableIds().getFirst();
        send(post(tablesUrl() + "/" + first + "/switch-off"), ownerToken, "").andExpect(status().isOk())
            .andExpect(jsonPath("$.active").value(false));
        send(post(tablesUrl()), ownerToken, table(1, 4, "")).andExpect(status().isCreated());
        send(post(tablesUrl() + "/" + first + "/switch-on"), ownerToken, "").andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_NUMBER_TAKEN"));
    }

    @Test
    void aTableWithComingBookingsIsNotSwitchedOff() throws Exception {
        start(1, 0, 0);
        var table = tableIds().getFirst();
        var booking = booked("19:00", 2);
        accept(booking).andExpect(status().isOk());

        send(post(tablesUrl() + "/" + table + "/switch-off"), ownerToken, "").andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_HAS_BOOKINGS"))
            .andExpect(jsonPath("$.bookings", hasSize(1)))
            .andExpect(jsonPath("$.bookings[0].id").value(booking));

        send(post("/api/v1/vendor/bookings/" + booking + "/cancel"), ownerToken, "{\"reason\":\"Panne\"}")
            .andExpect(status().isOk());
        send(post(tablesUrl() + "/" + table + "/switch-off"), ownerToken, "").andExpect(status().isOk());
    }

    @Test
    void onlyThoseWhoManageTheLocationTouchItsTables() throws Exception {
        start(1, 0, 0);
        var table = tableIds().getFirst();
        var staff = vendorToken(seed.staffAccount(business, "STAFF"));
        var stranger = vendorToken(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE"), "OWNER"));

        send(post(tablesUrl()), staff, table(9, 2, "")).andExpect(status().isForbidden());
        send(post(tablesUrl()), stranger, table(9, 2, "")).andExpect(status().isNotFound());
        send(put(tablesUrl() + "/" + table), stranger, table(9, 2, "")).andExpect(status().isNotFound());
        send(post(tablesUrl() + "/" + table + "/switch-off"), stranger, "").andExpect(status().isNotFound());
        mockMvc.perform(get(tablesUrl()).header("Authorization", stranger)).andExpect(status().isNotFound());
        mockMvc.perform(get(tablesUrl()).header("Authorization", awa)).andExpect(status().isUnauthorized());
    }

    @Test
    void aTableTakenAtSevenIsFreeAgainAtNine() throws Exception {
        start(1, 0, 0);
        accept(booked("19:00", 2)).andExpect(status().isOk()).andExpect(jsonPath("$.tables[*].number", contains(1)));

        book("20:00", 2).andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
        book("20:30", 2).andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
        slot("20:30", 2).andExpect(jsonPath(availabilityAt("20:30"), contains(false)))
            .andExpect(jsonPath(availabilityAt("21:00"), contains(true)));
        book("21:00", 2).andExpect(status().isCreated());
    }

    @Test
    void freeSeatsSpreadOverSmallTablesDoNotSeatAGroupThatFitsALargerOne() throws Exception {
        start(2, 1, 0);
        acceptAt(booked("19:00", 2), tableIds().get(2)).andExpect(status().isOk());

        slot("19:00", 4).andExpect(jsonPath(availabilityAt("19:00"), contains(false)));
        slot("19:00", 2).andExpect(jsonPath(availabilityAt("19:00"), contains(true)));
    }

    @Test
    void aGroupLargerThanEveryTableUsesSeveral() throws Exception {
        start(4, 0, 0);
        accept(booked("19:00", 8)).andExpect(status().isOk()).andExpect(jsonPath("$.tables", hasSize(4)));
        slot("19:00", 2).andExpect(jsonPath(availabilityAt("19:00"), contains(false)));
        book("19:30", 8).andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
        accept(booked("12:00", 2)).andExpect(status().isOk());
        book("12:30", 8).andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
    }

    @Test
    void theSmallestTableThatFitsIsProposedAndAnotherCanBeChosen() throws Exception {
        start(1, 2, 0);
        var tables = tableIds();
        accept(booked("19:00", 2)).andExpect(jsonPath("$.tables[*].number", contains(1)));
        var second = booked("19:00", 2);
        mockMvc.perform(get("/api/v1/vendor/bookings/" + second + "/tables").header("Authorization", ownerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[*].number", contains(1, 2, 3)))
            .andExpect(jsonPath("$[*].free", contains(false, true, true)))
            .andExpect(jsonPath("$[*].proposed", contains(false, true, false)));

        acceptAt(second, tables.get(0)).andExpect(jsonPath("$.code").value("BOOKING_TABLE_TAKEN"));
        acceptAt(second, UUID.randomUUID().toString()).andExpect(jsonPath("$.code").value("BOOKING_UNKNOWN_TABLE"));
        acceptAt(second, tables.get(2)).andExpect(status().isOk()).andExpect(jsonPath("$.tables[*].number", contains(3)));
    }

    @Test
    void theChosenTablesMustSeatTheWholeGroup() throws Exception {
        start(2, 1, 0);
        var tables = tableIds();
        var group = booked("19:00", 4);

        acceptAt(group, tables.get(0)).andExpect(jsonPath("$.code").value("BOOKING_TABLES_TOO_SMALL"));
        acceptAt(group, tables.get(0), tables.get(1)).andExpect(status().isOk())
            .andExpect(jsonPath("$.tables", hasSize(2)));
    }

    @Test
    void anAcceptedBookingMovesToAnotherFreeTable() throws Exception {
        start(3, 0, 0);
        var tables = tableIds();
        var first = booked("19:00", 2);
        accept(first);
        acceptAt(booked("19:00", 2), tables.get(1)).andExpect(status().isOk());

        send(put("/api/v1/vendor/bookings/" + first + "/tables"), ownerToken, tablesJson(tables.get(1)))
            .andExpect(jsonPath("$.code").value("BOOKING_TABLE_TAKEN"));
        send(put("/api/v1/vendor/bookings/" + first + "/tables"), ownerToken, tablesJson(tables.get(2)))
            .andExpect(status().isOk()).andExpect(jsonPath("$.tables[*].number", contains(3)));
        acceptAt(booked("19:00", 2), tables.get(0)).andExpect(status().isOk());

        var waiting = booked("12:00", 2);
        send(put("/api/v1/vendor/bookings/" + waiting + "/tables"), ownerToken, tablesJson(tables.get(0)))
            .andExpect(status().isConflict());
    }

    private ResultActions move(String bookingId, String body) throws Exception {
        return send(put("/api/v1/vendor/bookings/" + bookingId + "/tables"), ownerToken, body);
    }

    private ResultActions asCustomer(String bookingId, String token) throws Exception {
        return mockMvc.perform(get("/api/v1/customer/bookings/" + bookingId).header("Authorization", token));
    }

    private String bookedBy(String token, String time) throws Exception {
        return JsonPath.read(send(post("/api/v1/customer/bookings"), token, bookingBody(time, 2))
            .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString(), "$.id");
    }

    @Test
    void theCustomerSeesTheirTableOnlyOnceTheBookingIsAccepted() throws Exception {
        send(post(tablesUrl()), ownerToken, table(6, 2, "Terrasse"));
        var booking = bookedBy(awa, "19:00");
        asCustomer(booking, awa).andExpect(status().isOk()).andExpect(jsonPath("$.tables", empty()));

        accept(booking).andExpect(status().isOk());

        asCustomer(booking, awa)
            .andExpect(jsonPath("$.tables[*].number", contains(6))).andExpect(jsonPath("$.tables[0].area").value("Terrasse"))
            .andExpect(jsonPath("$.endsAt").exists()).andExpect(jsonPath("$.tableChangedAt").doesNotExist());
        mockMvc.perform(get("/api/v1/customer/bookings").header("Authorization", awa))
            .andExpect(jsonPath("$.items[0].tables[*].number", contains(6)));
        asCustomer(booking, customerToken()).andExpect(status().isNotFound());
    }

    @Test
    void aTableChangeIsShownToTheCustomerUntilTheBookingIsRevised() throws Exception {
        start(3, 0, 0);
        var tables = tableIds();
        var booking = bookedBy(awa, "19:00");
        acceptAt(booking, tables.get(0)).andExpect(status().isOk());

        move(booking, tablesJson(tables.get(0))).andExpect(status().isOk());
        asCustomer(booking, awa).andExpect(jsonPath("$.tableChangedAt").doesNotExist());

        move(booking, "{\"tableIds\":[\"" + tables.get(2) + "\"],\"message\":\"Plus au calme\"}").andExpect(status().isOk());
        asCustomer(booking, awa).andExpect(jsonPath("$.tables[*].number", contains(3)))
            .andExpect(jsonPath("$.tableChangedAt").value(NOW.toString()));

        send(put("/api/v1/customer/bookings/" + booking), awa, bookingBody("20:00", 2)).andExpect(status().isOk());
        asCustomer(booking, awa).andExpect(jsonPath("$.tables", empty())).andExpect(jsonPath("$.tableChangedAt").doesNotExist());
    }

    @Test
    void aTooLongWordIsRefusedAndNothingMoves() throws Exception {
        start(2, 0, 0);
        var tables = tableIds();
        var booking = bookedBy(awa, "19:00");
        acceptAt(booking, tables.get(0)).andExpect(status().isOk());

        move(booking, "{\"tableIds\":[\"%s\"],\"message\":\"%s\"}".formatted(tables.get(1), "a".repeat(201)))
            .andExpect(status().isBadRequest());

        asCustomer(booking, awa).andExpect(jsonPath("$.tables[*].number", contains(1)));
    }

    @Test
    void theRestaurantSeesHowManyTimesTheCustomerCameBeforeAndOnlyAtItsOwnTables() throws Exception {
        start(3, 0, 0);
        var customer = seed.customer("Awa Keita");
        var token = "Bearer " + tokenService.issueAccessToken(
            customer, ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
        seed.pastVisit(customer, business, location, NOW.minus(Duration.ofDays(30)), "ARRIVED");
        seed.pastVisit(customer, business, location, NOW.minus(Duration.ofDays(20)), "ARRIVED");
        seed.pastVisit(customer, business, location, NOW.minus(Duration.ofDays(10)), "NO_SHOW");
        var elsewhere = seed.business("Chez Bakary", "ACTIVE");
        seed.pastVisit(
            customer, elsewhere, seed.location(elsewhere, "Bakary", 12.64, -8.0, "OPEN", 5000),
            NOW.minus(Duration.ofDays(5)), "ARRIVED");
        var booking = bookedBy(token, "19:00");

        mockMvc.perform(get("/api/v1/vendor/bookings/" + booking).header("Authorization", ownerToken))
            .andExpect(jsonPath("$.customer.earlierVisits").value(2));
    }

    @Test
    void twoAcceptancesOfOneTableAtTheSameMomentOnlyOneWins() throws Exception {
        start(1, 0, 0);
        var first = booked("19:00", 2);
        var second = booked("20:00", 2);
        try (var pool = Executors.newFixedThreadPool(2)) {
            var answers = pool.invokeAll(List.<Callable<Integer>>of(
                () -> accept(first).andReturn().getResponse().getStatus(),
                () -> accept(second).andReturn().getResponse().getStatus()));
            assertThat(List.of(answers.get(0).get(), answers.get(1).get())).containsExactlyInAnyOrder(200, 422);
        }
    }

    @Test
    void theDatabaseItselfRefusesTwoBookingsOnOneTable() throws Exception {
        start(1, 0, 0);
        var table = UUID.fromString(tableIds().getFirst());
        var first = booked("19:00", 2);
        var second = booked("20:00", 2);
        seed.holdTable(UUID.fromString(first), business, table, "2026-10-10T19:00:00Z", "2026-10-10T21:00:00Z");

        assertThatThrownBy(() -> seed.holdTable(
                UUID.fromString(second), business, table, "2026-10-10T20:00:00Z", "2026-10-10T22:00:00Z"))
            .hasMessageContaining("booking_table_once_at_a_time");
    }

    @Test
    void aCustomerWhoChangesOrCancelsGivesTheTableBack() throws Exception {
        start(1, 0, 0);
        var request = """
            {"locationId":"%s","date":"2026-10-10","time":"19:00","partySize":2,"occasion":"DINNER",
             "contactPhone":"+22370000001","items":[]}
            """.formatted(location);
        String booking = JsonPath.read(
            send(post("/api/v1/customer/bookings"), awa, request).andReturn().getResponse().getContentAsString(), "$.id");
        accept(booking).andExpect(status().isOk());

        send(put("/api/v1/customer/bookings/" + booking), awa, request.replace("19:00", "19:30")).andExpect(status().isOk());
        slot("19:00", 2).andExpect(jsonPath(availabilityAt("19:00"), contains(true)));
        accept(booking).andExpect(status().isOk());
        slot("19:00", 2).andExpect(jsonPath(availabilityAt("19:00"), contains(false)));
        send(post("/api/v1/customer/bookings/" + booking + "/cancel"), awa, "{\"reason\":\"Malade\"}")
            .andExpect(status().isOk());
        slot("19:00", 2).andExpect(jsonPath(availabilityAt("19:00"), contains(true)));
    }

    @Test
    void bookingsAcceptedBeforeTheTablesExistedStillTakeRoom() throws Exception {
        accept(booked("19:00", 2)).andExpect(status().isOk()).andExpect(jsonPath("$.tables", empty()));
        start(1, 0, 0);

        slot("19:00", 2).andExpect(jsonPath(availabilityAt("19:00"), contains(false)));
        slot("12:00", 2).andExpect(jsonPath(availabilityAt("12:00"), contains(true)));
    }

    @Test
    void aLocationStopsTakingBookingsWhenItSaysSoOrHasNoTableLeft() throws Exception {
        start(1, 0, 0);
        var settings = "/api/v1/vendor/locations/" + location + "/booking-settings";
        var refused = "{\"acceptsBookings\":false,\"visitMinutes\":120,\"minNoticeHours\":2,\"largestParty\":20,\"closedDays\":[]}";
        var waiting = booked("19:00", 2);
        send(put(settings), ownerToken, refused).andExpect(status().isOk())
            .andExpect(jsonPath("$.acceptsBookings").value(false));
        book("12:00", 2).andExpect(jsonPath("$.code").value("BOOKING_NOT_ACCEPTING"));
        accept(waiting).andExpect(status().isOk());

        send(put(settings), ownerToken, refused.replace("false", "true")).andExpect(status().isOk());
        book("12:00", 2).andExpect(status().isCreated());
        send(post("/api/v1/vendor/bookings/" + waiting + "/cancel"), ownerToken, "{\"reason\":\"Panne\"}");
        send(post(tablesUrl() + "/" + tableIds().getFirst() + "/switch-off"), ownerToken, "").andExpect(status().isOk());
        book("13:00", 2).andExpect(jsonPath("$.code").value("BOOKING_NOT_ACCEPTING"));
    }
}
