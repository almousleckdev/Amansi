package com.amansi.booking.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import org.junit.jupiter.api.Test;

import java.time.Duration;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class BookingReportIntegrationTests extends TableOrderTestBase {

    private static final String REPORT = "/api/v1/vendor/analytics/bookings";

    private void visit(int daysAgo, int hoursLater, String attendance) {
        seed.pastVisit(
            seed.customer("Awa Traore"), business, location,
            NOON.minus(Duration.ofDays(daysAgo)).plus(Duration.ofHours(hoursLater)), attendance);
    }

    @Test
    void thePeriodTellsWhoCameWhoDidNotAndHowFullTheRoomWas() throws Exception {
        var seats = seed.seatsOf(table);
        visit(1, 0, "ARRIVED");
        visit(1, 1, "ARRIVED");
        visit(1, 5, "ARRIVED");
        visit(2, 0, "NO_SHOW");
        visit(40, 0, "ARRIVED");
        seed.booking(seed.customer("Fanta"), business, location, NOON.minus(Duration.ofDays(3)), 4, "CANCELLED");
        var rival = seed.business("Chez Bakary", "ACTIVE");
        var theirs = seed.location(rival, "Bakary", 12.64, -8.0, "OPEN", 5000);
        seed.pastVisit(customer, rival, theirs, NOON.minus(Duration.ofDays(1)), "ARRIVED");

        read(REPORT, owner).andExpect(status().isOk())
            .andExpect(jsonPath("$.current.people").value(6)).andExpect(jsonPath("$.current.arrived").value(3))
            .andExpect(jsonPath("$.current.cancelled").value(1)).andExpect(jsonPath("$.current.missed").value(1))
            .andExpect(jsonPath("$.previous.people").value(2)).andExpect(jsonPath("$.weekdays", hasSize(7)))
            .andExpect(jsonPath("$.weekdays[4].people").value(6)).andExpect(jsonPath("$.weekdays[0].people").value(0))
            .andExpect(jsonPath("$.roomFilledPercent").value(Math.min(100, Math.round(400.0 / seats))));
    }

    @Test
    void aPeriodWithoutBookingsHasNoRoomFigure() throws Exception {
        read(REPORT, owner).andExpect(jsonPath("$.current.people").value(0))
            .andExpect(jsonPath("$.roomFilledPercent").doesNotExist());
        read(REPORT, client).andExpect(status().isUnauthorized());
    }
}
