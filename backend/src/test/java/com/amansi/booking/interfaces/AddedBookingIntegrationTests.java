package com.amansi.booking.interfaces;

import com.amansi.booking.application.AddedGuestErasureService;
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
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Executors;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(MutableClockConfiguration.class)
class AddedBookingIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String BOOKINGS = "/api/v1/vendor/bookings";
    private static final Instant NOON =
        MutableClockConfiguration.START.truncatedTo(ChronoUnit.DAYS).plus(Duration.ofHours(12));
    private static final LocalDate TODAY = LocalDate.ofInstant(NOON, ZoneOffset.UTC);

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Autowired
    AddedGuestErasureService erasure;

    @Autowired
    MutableClock clock;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    String owner;

    @BeforeEach
    void aRestaurantWithATableForTwoAndOneForFour() throws Exception {
        goTo(NOON.plus(Duration.ofMinutes(10)));
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "23:00");
        owner = staff(business, "OWNER");
        send(post("/api/v1/vendor/locations/" + location + "/tables/start"), owner,
            "{\"tablesOfTwo\":1,\"tablesOfFour\":1,\"tablesOfEight\":0}").andExpect(status().isCreated());
    }

    private void goTo(Instant moment) {
        clock.advance(Duration.between(clock.instant(), moment));
    }

    private String staff(UUID restaurant, String role) {
        return token(seed.staffAccount(restaurant, role), ActorType.VENDOR_STAFF);
    }

    private String token(UUID account, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(account, type, TokenPurpose.ACCESS, Duration.ofDays(90));
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, String body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private String wanted(UUID requestId, String time, int partySize, String more) {
        return wanted(requestId, TODAY, time, partySize, more);
    }

    private String wanted(UUID requestId, LocalDate day, String time, int partySize, String more) {
        return """
            {"requestId":"%s","locationId":"%s","date":"%s","time":"%s","partySize":%d,"name":" Moussa Keita ",
             "contactPhone":"+22370000042"%s}
            """.formatted(requestId, location, day, time, partySize, more);
    }

    private ResultActions add(String time, int partySize) throws Exception {
        return send(post(BOOKINGS), owner, wanted(UUID.randomUUID(), time, partySize, ""));
    }

    private static String idIn(ResultActions answer) throws Exception {
        return JsonPath.read(answer.andReturn().getResponse().getContentAsString(), "$.id");
    }

    private ResultActions freeTables(String token, String time, int partySize) throws Exception {
        return mockMvc.perform(get(BOOKINGS + "/free-tables").header("Authorization", token)
            .param("locationId", location.toString()).param("date", TODAY.toString()).param("time", time)
            .param("partySize", String.valueOf(partySize)));
    }

    @Test
    void itIsAcceptedAtOnceWithTheSmallestTableThatFits() throws Exception {
        var id = idIn(add("12:30", 2).andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("ACCEPTED"))
            .andExpect(jsonPath("$.addedByRestaurant").value(true))
            .andExpect(jsonPath("$.customer.name").value("Moussa Keita"))
            .andExpect(jsonPath("$.contactPhone").value("+22370000042"))
            .andExpect(jsonPath("$.tables[*].number", contains(1))));

        mockMvc.perform(get(BOOKINGS + "/agenda").header("Authorization", owner).param("locationId", location.toString()))
            .andExpect(jsonPath("$.bookings[*].id", contains(id)))
            .andExpect(jsonPath("$.bookings[0].customer.name").value("Moussa Keita"));
    }

    @Test
    void someoneWhoWalksInTakesTheHalfHourInProgressButNotAnEarlierOne() throws Exception {
        add("12:00", 2).andExpect(status().isCreated());
        add("11:30", 2).andExpect(jsonPath("$.code").value("BOOKING_PASSED"));
        add("12:45", 2).andExpect(jsonPath("$.code").value("BOOKING_NOT_ON_THE_HALF_HOUR"));
        add("22:30", 2).andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
        send(post(BOOKINGS), owner, wanted(UUID.randomUUID(), TODAY.plusDays(61), "19:00", 2, ""))
            .andExpect(jsonPath("$.code").value("BOOKING_TOO_FAR"));
    }

    @Test
    void theLimitsOnClientRequestsDoNotStopTheRestaurant() throws Exception {
        send(put("/api/v1/vendor/locations/" + location + "/booking-settings"), owner, """
            {"acceptsBookings":false,"visitMinutes":120,"minNoticeHours":48,"largestParty":2,"closedDays":["%s"]}
            """.formatted(TODAY)).andExpect(status().isOk());

        add("19:00", 4).andExpect(status().isCreated());
    }

    @Test
    void aTableIsNeverGivenTwice() throws Exception {
        add("19:00", 4).andExpect(status().isCreated()).andExpect(jsonPath("$.tables[*].number", contains(2)));

        add("20:30", 4).andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
        add("21:00", 4).andExpect(status().isCreated());
        add("19:00", 7).andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
    }

    @Test
    void theRestaurantSeesTheFreeTablesAndChoosesOne() throws Exception {
        add("19:00", 2).andExpect(status().isCreated());

        var choices = freeTables(owner, "20:00", 1).andExpect(status().isOk())
            .andExpect(jsonPath("$[*].free", contains(false, true)))
            .andExpect(jsonPath("$[*].proposed", contains(false, true)))
            .andReturn().getResponse().getContentAsString();
        List<String> ids = JsonPath.read(choices, "$[*].id");

        send(post(BOOKINGS), owner, wanted(UUID.randomUUID(), "20:00", 2, ",\"tableIds\":[\"" + ids.getFirst() + "\"]"))
            .andExpect(jsonPath("$.code").value("BOOKING_TABLE_TAKEN"));
        send(post(BOOKINGS), owner, wanted(UUID.randomUUID(), "20:00", 2, ",\"tableIds\":[\"" + ids.getLast() + "\"]"))
            .andExpect(status().isCreated()).andExpect(jsonPath("$.tables[*].number", contains(2)));
    }

    private ResultActions freeTimes(String token, int partySize) throws Exception {
        return mockMvc.perform(get(BOOKINGS + "/free-times").header("Authorization", token)
            .param("locationId", location.toString()).param("date", TODAY.toString())
            .param("partySize", String.valueOf(partySize)));
    }

    private static String freeAt(String time) {
        return "$[?(@.startsAt=='" + TODAY + "T" + time + ":00Z')].available";
    }

    @Test
    void theRestaurantSeesWhichTimesAreFreeFromNowOn() throws Exception {
        add("19:00", 4).andExpect(status().isCreated());

        freeTimes(owner, 4).andExpect(status().isOk())
            .andExpect(jsonPath(freeAt("11:30")).value(false))
            .andExpect(jsonPath(freeAt("12:00")).value(true))
            .andExpect(jsonPath(freeAt("20:30")).value(false))
            .andExpect(jsonPath(freeAt("21:00")).value(true))
            .andExpect(jsonPath(freeAt("22:30")).isEmpty());
        freeTimes(staff(seed.business("Chez Bakary", "ACTIVE"), "OWNER"), 4).andExpect(status().isNotFound());
    }

    @Test
    void aRepeatedRequestGivesTheSameBooking() throws Exception {
        var request = UUID.randomUUID();
        var first = idIn(send(post(BOOKINGS), owner, wanted(request, "12:30", 2, "")));
        goTo(NOON.plus(Duration.ofHours(2)));

        assertThat(idIn(send(post(BOOKINGS), owner, wanted(request, "12:30", 2, "")).andExpect(status().isCreated())))
            .isEqualTo(first);
        send(post(BOOKINGS), owner, wanted(request, "19:00", 2, "")).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("REQUEST_ALREADY_USED"));
    }

    @Test
    void twoTapsAtTheSameMomentMakeOneBooking() throws Exception {
        var body = wanted(UUID.randomUUID(), "19:00", 2, "");
        try (var taps = Executors.newFixedThreadPool(4)) {
            var answers = IntStream.range(0, 4).mapToObj(tap -> taps.submit(() -> idIn(send(post(BOOKINGS), owner, body))))
                .toList();
            for (var answer : answers) {
                assertThat(answer.get()).isEqualTo(answers.getFirst().get());
            }
        }

        freeTables(owner, "19:00", 1).andExpect(jsonPath("$[*].free", contains(false, true)));
    }

    @Test
    void itIsFollowedAndCancelledLikeAnyOther() throws Exception {
        var first = idIn(add("12:00", 2));
        send(post(BOOKINGS + "/" + first + "/arrived"), owner, "").andExpect(status().isOk())
            .andExpect(jsonPath("$.attendance").value("ARRIVED"));
        var second = idIn(add("19:00", 2));
        send(post(BOOKINGS + "/" + second + "/cancel"), owner, "{\"reason\":\"Il a rappelé\"}").andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CANCELLED"));

        add("19:00", 2).andExpect(jsonPath("$.tables[*].number", contains(1)));
    }

    @Test
    void anotherRestaurantNeitherAddsNorSeesAnything() throws Exception {
        var id = idIn(add("19:00", 2));
        var stranger = staff(seed.business("Chez Bakary", "ACTIVE"), "OWNER");

        send(post(BOOKINGS), stranger, wanted(UUID.randomUUID(), "19:00", 2, "")).andExpect(status().isNotFound());
        freeTables(stranger, "19:00", 2).andExpect(status().isNotFound());
        mockMvc.perform(get(BOOKINGS + "/" + id).header("Authorization", stranger)).andExpect(status().isNotFound());
        mockMvc.perform(get(BOOKINGS).param("view", "UPCOMING").header("Authorization", stranger))
            .andExpect(jsonPath("$.items", hasSize(0)));
    }

    @Test
    void noCustomerReadsIt() throws Exception {
        add("19:00", 2).andExpect(status().isCreated());
        var customer = token(UUID.randomUUID(), ActorType.CUSTOMER);

        mockMvc.perform(get("/api/v1/customer/bookings").header("Authorization", customer))
            .andExpect(jsonPath("$.items", hasSize(0)));
        send(post(BOOKINGS), customer, wanted(UUID.randomUUID(), "19:00", 2, "")).andExpect(status().isUnauthorized());
    }

    @Test
    void itNeedsANameAndAPhoneNumber() throws Exception {
        var complete = wanted(UUID.randomUUID(), "19:00", 2, "");

        for (var incomplete : List.of(
                complete.replace(" Moussa Keita ", "  "), complete.replace(" Moussa Keita ", "M".repeat(81)),
                complete.replace("+22370000042", ""), complete.replace("+22370000042", "70"),
                complete.replace("\"partySize\":2", "\"partySize\":0"))) {
            send(post(BOOKINGS), owner, incomplete).andExpect(status().isBadRequest());
        }
    }

    @Test
    void theNameAndPhoneNumberAreErasedThirtyDaysAfterTheBooking() throws Exception {
        var added = idIn(add("19:00", 2));
        var requested = seed.booking(
            UUID.randomUUID(), business, location, NOON.plus(Duration.ofHours(7)), 2, "DECLINED");
        var due = NOON.plus(Duration.ofHours(7)).plus(Duration.ofDays(30));

        goTo(due.minusSeconds(1));
        erasure.eraseDue();
        read(added).andExpect(jsonPath("$.customer.name").value("Moussa Keita"));
        goTo(due);
        erasure.eraseDue();

        read(added).andExpect(jsonPath("$.customer.name").isEmpty())
            .andExpect(jsonPath("$.contactPhone").value("+99900000000000"))
            .andExpect(jsonPath("$.addedByRestaurant").value(true))
            .andExpect(jsonPath("$.partySize").value(2));
        read(requested.toString()).andExpect(jsonPath("$.contactPhone").value("+22370000009"))
            .andExpect(jsonPath("$.addedByRestaurant").value(false));
        assertThat(erasure.eraseDue()).isZero();
    }

    private ResultActions read(String bookingId) throws Exception {
        return mockMvc.perform(get(BOOKINGS + "/" + bookingId).header("Authorization", owner));
    }
}
