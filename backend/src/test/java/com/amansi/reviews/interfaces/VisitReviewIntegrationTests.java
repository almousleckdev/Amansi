package com.amansi.reviews.interfaces;

import com.amansi.cartordering.TableFriendsTestBase;
import com.amansi.reviews.application.VisitReviewRequestService;
import org.awaitility.Awaitility;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class VisitReviewIntegrationTests extends TableFriendsTestBase {

    private static final String TO_REVIEW = "/api/v1/customer/visits-to-review";
    private static final String FIVE_STARS = "{\"rating\":5}";

    @Autowired
    VisitReviewRequestService requests;

    private void freed(String visit) throws Exception {
        post(VENDOR_VISITS + visit + "/free", owner).andExpect(status().isOk());
    }

    private String settledVisit() throws Exception {
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        collect(visit, owner, RICE, UUID.randomUUID()).andExpect(status().isOk());
        freed(visit);
        return visit;
    }

    private void waiting(String token, int visits) {
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            read(TO_REVIEW, token).andExpect(jsonPath("$", hasSize(visits))));
    }

    private String toReview(String token) throws Exception {
        waiting(token, 1);
        return value(read(TO_REVIEW, token), "$[0].id");
    }

    private ResultActions write(String visitToReview, String token, String body) throws Exception {
        return send(MockMvcRequestBuilders.post(TO_REVIEW + "/" + visitToReview + "/review"), token, body);
    }

    private UUID booked(Instant startsAt) throws Exception {
        var booking = seed.booking(customer, business, location, startsAt, 2, "ACCEPTED");
        post("/api/v1/vendor/bookings/" + booking + "/arrived", owner).andExpect(status().isOk());
        return booking;
    }

    @Test
    void aVisitReviewCountsInTheScoreAndShowsItsMarksEverywhere() throws Exception {
        settledVisit();
        write(toReview(client), client,
            "{\"rating\":4,\"foodRating\":5,\"serviceRating\":3,\"comment\":\" Très bon \"}")
            .andExpect(status().isCreated()).andExpect(jsonPath("$.kind").value("ON_SITE"))
            .andExpect(jsonPath("$.orderId").isEmpty());
        read("/api/v1/customer/storefront/locations/" + location + "/reviews", client)
            .andExpect(jsonPath("$.reviews.items[0].kind").value("ON_SITE"))
            .andExpect(jsonPath("$.reviews.items[0].marks.food").value(5))
            .andExpect(jsonPath("$.reviews.items[0].marks.atmosphere").isEmpty())
            .andExpect(jsonPath("$.reviews.items[0].comment").value("Très bon"));
        read("/api/v1/vendor/reviews", owner).andExpect(jsonPath("$.reviews.items[0].kind").value("ON_SITE"))
            .andExpect(jsonPath("$.reviews.items[0].marks.service").value(3));
        read("/api/v1/customer/reviews", client).andExpect(jsonPath("$[0].kind").value("ON_SITE"));
        waiting(client, 0);
    }

    @Test
    void aVisitIsReviewedOnceEvenByTwoRequestsAtTheSameTime() throws Exception {
        settledVisit();
        var visit = toReview(client);
        var answers = atTheSameTime(2, ignored -> {
            try {
                return write(visit, client, FIVE_STARS);
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });
        assertThat(answers).containsExactlyInAnyOrder(201, 409);
        write(visit, client, FIVE_STARS).andExpect(jsonPath("$.code").value("ALREADY_REVIEWED"));
    }

    @Test
    void onlyPeopleWithAServedDishReviewAndEachTheirOwn() throws Exception {
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        joins(visit, moussa);
        collect(visit, owner, RICE, UUID.randomUUID()).andExpect(status().isOk());
        freed(visit);
        var mine = toReview(client);
        waiting(moussa, 0);
        write(mine, moussa, FIVE_STARS).andExpect(status().isNotFound());
    }

    @Test
    void friendsWhoAteBothReviewTheSameVisit() throws Exception {
        var visit = visitWithMoussaServed();
        collect(visit, owner, dueAt(visit), UUID.randomUUID()).andExpect(status().isOk());
        freed(visit);
        write(toReview(client), client, FIVE_STARS).andExpect(status().isCreated());
        write(toReview(moussa), moussa, "{\"rating\":2}").andExpect(status().isCreated());
    }

    private long dueAt(String visit) throws Exception {
        return ((Number) value(read(VENDOR_VISITS + visit, owner), "$.dueInCash.amountMinorUnits")).longValue();
    }

    @Test
    void leavingWithoutPayingGivesNoReviewEvenWithABooking() throws Exception {
        booked(NOON);
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        send(MockMvcRequestBuilders.post(VENDOR_VISITS + visit + "/left-unpaid"), owner,
            "{\"reason\":\"Parti sans payer\"}").andExpect(status().isOk());
        clock.advance(Duration.ofHours(5));
        waiting(client, 0);
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 0);
    }

    @Test
    void aBookingAndItsTableOrderGiveOneReview() throws Exception {
        booked(NOON);
        settledVisit();
        clock.advance(Duration.ofHours(5));
        waiting(client, 1);
        write(toReview(client), client, FIVE_STARS).andExpect(status().isCreated());
        waiting(client, 0);
    }

    @Test
    void aBookingWithoutTableOrderIsReviewedOnceOverAndNotWhenTheArrivalIsTakenBack() throws Exception {
        var booking = booked(NOON);
        waiting(client, 0);
        post("/api/v1/vendor/bookings/" + booking + "/left", owner).andExpect(status().isOk());
        waiting(client, 1);
        send(MockMvcRequestBuilders.delete("/api/v1/vendor/bookings/" + booking + "/attendance"), owner, "")
            .andExpect(status().isOk());
        waiting(client, 0);
    }

    @Test
    void fourteenDaysLaterItIsTooLate() throws Exception {
        settledVisit();
        var visit = toReview(client);
        clock.advance(Duration.ofDays(14));
        waiting(client, 0);
        write(visit, client, FIVE_STARS).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("VISIT_NOT_REVIEWABLE"));
    }

    @Test
    void theRequestComesAfterAnHourThenOneReminderThenNothing() throws Exception {
        settledVisit();
        toReview(client);
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 0);
        clock.advance(Duration.ofMinutes(61));
        requests.ask();
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 1);
        clock.advance(Duration.ofDays(2));
        requests.ask();
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 2);
        clock.advance(Duration.ofDays(2));
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 2);
    }

    @Test
    void theNightWaitsForNineInTheMorning() throws Exception {
        clock.advance(Duration.ofHours(8).plusMinutes(30));
        settledVisit();
        toReview(client);
        clock.advance(Duration.ofHours(1));
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 0);
        clock.advance(Duration.ofHours(12));
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 1);
    }

    @Test
    void aReviewedVisitIsNeverAskedFor() throws Exception {
        settledVisit();
        write(toReview(client), client, FIVE_STARS).andExpect(status().isCreated());
        clock.advance(Duration.ofHours(2));
        requests.ask();
        customerIsTold(client, "VISIT_REVIEW_ASKED", 0);
    }
}
