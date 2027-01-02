package com.amansi.booking.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class BookingArrivalIntegrationTests extends TableOrderTestBase {

    private UUID booked(Instant startsAt, String status) {
        var booking = seed.booking(customer, business, location, startsAt, 2, status);
        seed.holdTable(
            booking, business, table, startsAt.toString(), startsAt.plus(Duration.ofHours(2)).toString());
        return booking;
    }

    private ResultActions scan(UUID scanned, String token) throws Exception {
        return send(MockMvcRequestBuilders.post("/api/v1/customer/booking-arrivals"), token,
            "{\"tableCode\":\"%s\"}".formatted(seed.tableCode(scanned)));
    }

    private ResultActions seenByTheRestaurant(UUID booking) throws Exception {
        return read("/api/v1/vendor/bookings/" + booking, owner);
    }

    @Test
    void scanningTheBookedTableMarksTheGuestAsArrivedOnce() throws Exception {
        var booking = booked(NOON.plus(Duration.ofMinutes(30)), "ACCEPTED");
        scan(table, client).andExpect(status().isOk()).andExpect(jsonPath("$.outcome").value("ARRIVED"))
            .andExpect(jsonPath("$.booking.id").value(booking.toString()));
        scan(table, client).andExpect(jsonPath("$.outcome").value("ARRIVED"));
        seenByTheRestaurant(booking).andExpect(jsonPath("$.attendance").value("ARRIVED"));
    }

    @Test
    void anotherTableNamesTheRightOneAndMarksNothing() throws Exception {
        var booking = booked(NOON, "ACCEPTED");
        scan(seed.diningTable(business, location, 7, true), client)
            .andExpect(jsonPath("$.outcome").value("OTHER_TABLE"))
            .andExpect(jsonPath("$.booking.tables[0].number").value(6));
        seenByTheRestaurant(booking).andExpect(jsonPath("$.attendance").isEmpty());
    }

    @Test
    void tooEarlyAnUnansweredRequestAndSomeoneElseAreNotExpected() throws Exception {
        seed.booking(customer, business, location, NOON.plus(Duration.ofMinutes(61)), 2, "ACCEPTED");
        scan(table, client).andExpect(jsonPath("$.outcome").value("NOT_EXPECTED"));
        seed.booking(customer, business, location, NOON.plus(Duration.ofMinutes(30)), 2, "PENDING");
        scan(table, client).andExpect(jsonPath("$.outcome").value("NOT_EXPECTED"));
        seed.booking(customer, business, location, NOON, 2, "ACCEPTED");
        scan(table, clientToken(seed.customer("Moussa Keita"))).andExpect(jsonPath("$.outcome").value("NOT_EXPECTED"));
    }

    @Test
    void aBookingWithoutATableYetAcceptsAnyTableOfTheAddress() throws Exception {
        var booking = seed.booking(customer, business, location, NOON, 2, "ACCEPTED");
        scan(table, client).andExpect(jsonPath("$.outcome").value("ARRIVED"))
            .andExpect(jsonPath("$.booking.id").value(booking.toString()));
    }
}
