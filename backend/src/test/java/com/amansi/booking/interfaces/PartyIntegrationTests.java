package com.amansi.booking.interfaces;

import com.amansi.booking.application.PartyFollowUpService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.AccountInbox;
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
import java.util.Collections;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;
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
class PartyIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant NOON =
        MutableClockConfiguration.START.truncatedTo(ChronoUnit.DAYS).plus(Duration.ofHours(12));
    private static final String PARTIES = "/api/v1/customer/parties";
    private static final String OFFERS = "/api/v1/vendor/parties/";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired PartyFollowUpService followUp;
    @Autowired AccountNotificationService notifications;
    @Autowired MutableClock clock;

    private StorefrontSeed seed;
    private UUID business;
    private UUID location;
    private String owner;
    private String staff;
    private String awa;
    private AccountInbox customerInbox;
    private AccountInbox restaurantInbox;

    @BeforeEach
    void aRestaurantWithThirtySixSeats() throws Exception {
        goTo(NOON);
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Fatou", "ACTIVE");
        location = seed.location(business, "Badalabougou", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "23:00");
        owner = token(seed.staffAccount(business, "OWNER"), ActorType.VENDOR_STAFF);
        staff = token(seed.staffAccount(business, "STAFF"), ActorType.VENDOR_STAFF);
        var awaId = seed.customer("Awa Traore");
        awa = token(awaId, ActorType.CUSTOMER);
        customerInbox = new AccountInbox(notifications, awaId);
        restaurantInbox = new AccountInbox(notifications, business);
        send(post("/api/v1/vendor/locations/" + location + "/tables/start"), owner,
            "{\"tablesOfTwo\":0,\"tablesOfFour\":3,\"tablesOfEight\":3}").andExpect(status().isCreated());
    }

    @Test
    void anAcceptedProposalBecomesABookingWithItsTables() throws Exception {
        var cake = extra("Gâteau", 15000, 2);
        var party = idOf(ask(awa, 10, 25, "19:00", "\"" + cake + "\"").andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("WAITING")).andExpect(jsonPath("$.extras[0].name").value("Gâteau")));
        assertThat(restaurantInbox.whenAtLeast(1)).singleElement()
            .satisfies(told -> assertThat(told.type()).isEqualTo(NotificationType.PARTY_REQUESTED));

        var offered = propose(party, "20:00", false, tables(party, "20:00")).andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PROPOSED")).andExpect(jsonPath("$.customer.name").value("Awa Traore"))
            .andExpect(jsonPath("$.proposal.pricePerPerson.amountMinorUnits").value(7500));
        assertThat(customerInbox.whenAtLeast(1)).singleElement()
            .satisfies(told -> assertThat(told.type()).isEqualTo(NotificationType.PARTY_PROPOSED));
        var booking = JsonPath.<String>read(accept(party, proposalOf(offered)).andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("ACCEPTED")).andReturn().getResponse().getContentAsString(), "$.bookingId");

        send(get("/api/v1/customer/bookings/" + booking), awa, "").andExpect(jsonPath("$.status").value("ACCEPTED"))
            .andExpect(jsonPath("$.partySize").value(25)).andExpect(jsonPath("$.partyId").value(party))
            .andExpect(jsonPath("$.startsAt").value(at(10, 20).toString()))
            .andExpect(jsonPath("$.extras[0].price.amountMinorUnits").value(15000));
        send(get("/api/v1/vendor/bookings/" + booking), owner, "").andExpect(status().isOk())
            .andExpect(jsonPath("$.extras", hasSize(1)));
        accept(party, proposalOf(offered)).andExpect(status().isOk()).andExpect(jsonPath("$.bookingId").value(booking));
    }

    @Test
    void theRestaurantSeesHowOftenTheCustomerCame() throws Exception {
        var booking = idOf(book(awa, 1, "19:00", ""));
        send(post("/api/v1/vendor/bookings/" + booking + "/accept"), owner, "").andExpect(status().is2xxSuccessful());
        goTo(at(1, 19));
        send(post("/api/v1/vendor/bookings/" + booking + "/arrived"), owner, "").andExpect(status().isOk());

        var party = idOf(ask(awa, 10, 25, "19:00", ""));

        send(get(OFFERS + party), owner, "").andExpect(status().isOk())
            .andExpect(jsonPath("$.customer.earlierVisits").value(1));
    }

    @Test
    void aPartyBookingIsNotChangedLikeATableForFour() throws Exception {
        var party = idOf(ask(awa, 10, 25, "19:00", ""));
        var booking = JsonPath.<String>read(
            accept(party, proposalOf(propose(party, "19:00", true, "")))
                .andReturn().getResponse().getContentAsString(), "$.bookingId");

        send(put("/api/v1/customer/bookings/" + booking), awa, """
            {"date":"%s","time":"12:00","partySize":4,"occasion":"DINNER","contactPhone":"+22370000001"}
            """.formatted(day(10))).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("BOOKING_IS_A_PARTY"));
    }

    @Test
    void theWholeAddressLeavesNoTableToAnyoneElse() throws Exception {
        var party = idOf(ask(awa, 10, 25, "19:00", ""));
        accept(party, proposalOf(propose(party, "19:00", true, ""))).andExpect(status().isOk());

        book(awa, 10, "19:30", "").andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_SLOT_FULL"));
        book(awa, 10, "12:00", "").andExpect(status().isCreated());
    }

    @Test
    void theWholeAddressIsRefusedWhenAnotherBookingIsAccepted() throws Exception {
        var party = idOf(ask(awa, 10, 25, "19:00", ""));
        var offer = proposalOf(propose(party, "19:00", true, "").andExpect(status().isOk()));
        var other = seed.booking(UUID.randomUUID(), business, location, at(10, 19), 4, "PENDING");
        send(post("/api/v1/vendor/bookings/" + other + "/accept"), owner, "").andExpect(status().isOk());

        accept(party, offer).andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_TABLE_TAKEN"));
        send(get(PARTIES + "/" + party), awa, "").andExpect(jsonPath("$.status").value("PROPOSED"));
        propose(party, "19:00", true, "").andExpect(status().isUnprocessableContent());
    }

    @Test
    void tablesTooSmallForThePartyAreRefused() throws Exception {
        var party = idOf(ask(awa, 10, 25, "19:00", ""));

        propose(party, "19:00", false, tables(party, "19:00").split(",")[0]).andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_TABLES_TOO_SMALL"));
    }

    @Test
    void onlyTheLatestProposalCanBeAccepted() throws Exception {
        var party = idOf(ask(awa, 10, 25, "19:00", ""));
        var first = proposalOf(propose(party, "19:00", true, ""));
        propose(party, "20:00", true, "").andExpect(status().isOk());

        accept(party, first).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("PARTY_PROPOSAL_CHANGED"));
    }

    @Test
    void aPartyIsBiggerThanATableAndAskedForInTime() throws Exception {
        ask(awa, 10, 4, "19:00", "").andExpect(jsonPath("$.code").value("BOOKING_PARTY_SIZE"));
        ask(awa, 10, 201, "19:00", "").andExpect(jsonPath("$.code").value("BOOKING_PARTY_SIZE"));
        ask(awa, 1, 25, "19:00", "").andExpect(jsonPath("$.code").value("BOOKING_TOO_SOON"));
        ask(awa, 181, 25, "19:00", "").andExpect(jsonPath("$.code").value("BOOKING_TOO_FAR"));
        ask(awa, 10, 25, "03:00", "").andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
        ask(awa, 2, 200, "19:00", "").andExpect(status().isCreated());
        ask(awa, 180, 25, "19:00", "").andExpect(status().isCreated());
    }

    @Test
    void aCustomerHasThreeRequestsOpenAtMost() throws Exception {
        for (var day = 10; day < 13; day++) {
            ask(awa, day, 25, "19:00", "").andExpect(status().isCreated());
        }
        ask(awa, 13, 25, "19:00", "").andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_TOO_MANY_PARTIES"));
    }

    @Test
    void aRequestWithoutAnAnswerIsRemindedOnceThenCloses() throws Exception {
        var party = idOf(ask(awa, 10, 25, "19:00", ""));
        goTo(NOON.plus(Duration.ofDays(1)));
        followUp.followUp();
        followUp.followUp();
        assertThat(restaurantInbox.whenAtLeast(2)).extracting(Notification::type)
            .containsExactlyInAnyOrder(NotificationType.PARTY_REQUESTED, NotificationType.PARTY_STILL_WAITING);

        goTo(NOON.plus(Duration.ofDays(3)));
        followUp.followUp();
        followUp.followUp();

        assertThat(customerInbox.whenAtLeast(1)).singleElement()
            .satisfies(told -> assertThat(told.type()).isEqualTo(NotificationType.PARTY_UNANSWERED));
        assertThat(customerInbox.typesAfterAPause()).hasSize(1);
        send(get(PARTIES + "?view=CLOSED"), awa, "").andExpect(jsonPath("$.items[0].status").value("EXPIRED"));
        propose(party, "19:00", true, "").andExpect(status().isConflict());
    }

    @Test
    void aProposalIsOverOnTheDayOfTheParty() throws Exception {
        var party = idOf(ask(awa, 2, 25, "19:00", ""));
        var offer = proposalOf(propose(party, "19:00", true, "").andExpect(status().isOk()));
        goTo(at(2, 0));

        accept(party, offer).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("PARTY_NO_LONGER_OPEN"));
    }

    @Test
    void theRestaurantDeclinesWithAReasonAndTheCustomerCancels() throws Exception {
        var declined = idOf(ask(awa, 10, 25, "19:00", ""));
        send(post(OFFERS + declined + "/decline"), owner, "{\"reason\":\" \"}").andExpect(status().isBadRequest());
        send(post(OFFERS + declined + "/decline"), owner, "{\"reason\":\"Déjà une fête\"}").andExpect(status().isOk());
        send(get(PARTIES + "/" + declined), awa, "").andExpect(jsonPath("$.reason").value("Déjà une fête"));

        var cancelled = idOf(ask(awa, 11, 25, "19:00", ""));
        send(post(PARTIES + "/" + cancelled + "/cancel"), awa, "").andExpect(jsonPath("$.status").value("CANCELLED"));
        propose(cancelled, "19:00", true, "").andExpect(status().isConflict());
    }

    @Test
    void nobodyElseSeesOrAnswersARequest() throws Exception {
        var party = idOf(ask(awa, 10, 25, "19:00", ""));
        var otherCustomer = token(seed.customer("Moussa Keita"), ActorType.CUSTOMER);
        var rival = seed.business("Chez Ali", "ACTIVE");
        var otherOwner = token(seed.staffAccount(rival, "OWNER"), ActorType.VENDOR_STAFF);

        send(get(PARTIES + "/" + party), otherCustomer, "").andExpect(status().isNotFound());
        send(post(PARTIES + "/" + party + "/cancel"), otherCustomer, "").andExpect(status().isNotFound());
        send(get(OFFERS + party), otherOwner, "").andExpect(status().isNotFound());
        send(post(OFFERS + party + "/decline"), otherOwner, "{\"reason\":\"Non\"}").andExpect(status().isNotFound());
        send(get("/api/v1/vendor/parties"), otherOwner, "").andExpect(jsonPath("$.total").value(0));
        send(get("/api/v1/vendor/locations/" + location + "/booking-extras"), otherOwner, "").andExpect(status().isNotFound());
    }

    @Test
    void extrasAreKeptWithTheirNameAndPriceOnTheBooking() throws Exception {
        var cake = extra("Gâteau", 15000, 2);
        var booking = idOf(book(awa, 3, "19:00", "\"" + cake + "\"").andExpect(status().isCreated())
            .andExpect(jsonPath("$.extras[0].price.amountMinorUnits").value(15000)));
        extras("{\"id\":\"%s\",\"name\":\"Gâteau\",\"priceMinorUnits\":20000,\"daysAhead\":2}".formatted(cake))
            .andExpect(status().isOk()).andExpect(jsonPath("$[0].id").value(cake));

        revise(booking, 4, "").andExpect(status().isOk())
            .andExpect(jsonPath("$.extras[0].price.amountMinorUnits").value(15000));
        revise(booking, 1, "").andExpect(jsonPath("$.code").value("BOOKING_EXTRA_TOO_LATE"));
        revise(booking, 4, ",\"extras\":[]").andExpect(status().isOk()).andExpect(jsonPath("$.extras", hasSize(0)));
    }

    @Test
    void anExtraIsAskedForInTimeAndOnlyIfTheRestaurantOffersIt() throws Exception {
        var cake = extra("Gâteau", 15000, 2);

        book(awa, 1, "19:00", "\"" + cake + "\"").andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_EXTRA_TOO_LATE"));
        book(awa, 3, "19:00", "\"" + UUID.randomUUID() + "\"").andExpect(jsonPath("$.code").value("BOOKING_UNKNOWN_EXTRA"));
    }

    @Test
    void theListOfExtrasIsPublicToReadAndKeptByManagers() throws Exception {
        extra("Musique", 0, 0);
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/booking-terms"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.extras[0].name").value("Musique"))
            .andExpect(jsonPath("$.extras[0].price.amountMinorUnits").value(0))
            .andExpect(jsonPath("$.largestParty").isNumber()).andExpect(jsonPath("$.largestGroup").value(200));

        send(put("/api/v1/vendor/locations/" + location + "/booking-extras"), staff, "{\"extras\":[]}")
            .andExpect(status().isForbidden());
        extras(String.join(",", Collections.nCopies(11, "{\"name\":\"X\",\"priceMinorUnits\":1,\"daysAhead\":0}")))
            .andExpect(status().isBadRequest());
    }

    private String extra(String name, long price, int daysAhead) throws Exception {
        return JsonPath.read(extras("{\"name\":\"%s\",\"priceMinorUnits\":%d,\"daysAhead\":%d}".formatted(name, price, daysAhead))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString(), "$[0].id");
    }

    private ResultActions extras(String offers) throws Exception {
        return send(
            put("/api/v1/vendor/locations/" + location + "/booking-extras"), owner, "{\"extras\":[" + offers + "]}");
    }

    private ResultActions ask(String customer, int inDays, int people, String time, String extras) throws Exception {
        return send(post(PARTIES), customer, """
            {"locationId":"%s","date":"%s","time":"%s","partySize":%d,"occasion":"BIRTHDAY","message":"Mes 30 ans",
             "contactPhone":"+22370000001","extras":[%s]}
            """.formatted(location, day(inDays), time, people, extras));
    }

    private ResultActions book(String customer, int inDays, String time, String extras) throws Exception {
        return send(post("/api/v1/customer/bookings"), customer, """
            {"locationId":"%s","date":"%s","time":"%s","partySize":4,"occasion":"DINNER","contactPhone":"+22370000001",
             "extras":[%s]}
            """.formatted(location, day(inDays), time, extras));
    }

    private ResultActions revise(String booking, int inDays, String extras) throws Exception {
        return send(put("/api/v1/customer/bookings/" + booking), awa, """
            {"date":"%s","time":"19:00","partySize":4,"occasion":"DINNER","contactPhone":"+22370000001"%s}
            """.formatted(day(inDays), extras));
    }

    private String tables(String party, String time) throws Exception {
        var choices = send(get(OFFERS + party + "/tables?time=" + time), owner, "").andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
        return JsonPath.<List<String>>read(choices, "$[?(@.proposed)].id").stream()
            .map(id -> "\"" + id + "\"").collect(Collectors.joining(","));
    }

    private ResultActions propose(String party, String time, boolean whole, String tables) throws Exception {
        return send(put(OFFERS + party + "/proposal"), owner, """
            {"time":"%s","included":"Entrée, plat et boisson","pricePerPersonMinorUnits":7500,"wholeAddress":%s,
             "tableIds":[%s]}
            """.formatted(time, whole, tables));
    }

    private ResultActions accept(String party, String proposal) throws Exception {
        return send(post(PARTIES + "/" + party + "/accept"), awa, "{\"proposalId\":\"" + proposal + "\"}");
    }

    private static String idOf(ResultActions answered) throws Exception {
        return JsonPath.read(answered.andReturn().getResponse().getContentAsString(), "$.id");
    }

    private static String proposalOf(ResultActions answered) throws Exception {
        return JsonPath.read(answered.andReturn().getResponse().getContentAsString(), "$.proposal.id");
    }

    private static LocalDate day(int inDays) {
        return LocalDate.ofInstant(NOON, ZoneOffset.UTC).plusDays(inDays);
    }

    private static Instant at(int inDays, int hour) {
        return day(inDays).atTime(hour, 0).toInstant(ZoneOffset.UTC);
    }

    private void goTo(Instant moment) {
        clock.advance(Duration.between(clock.instant(), moment));
    }

    private String token(UUID account, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(account, type, TokenPurpose.ACCESS, Duration.ofDays(30));
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, String body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }
}
