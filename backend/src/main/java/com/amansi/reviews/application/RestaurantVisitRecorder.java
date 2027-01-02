package com.amansi.reviews.application;

import com.amansi.booking.application.BookingAttendanceRecorded;
import com.amansi.cartordering.application.TableVisitEnded;
import com.amansi.reviews.domain.RestaurantVisit;
import com.amansi.reviews.domain.RestaurantVisitRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.UUID;

@Component
class RestaurantVisitRecorder {

    private final RestaurantVisitRepository visits;
    private final TransactionTemplate transaction;

    RestaurantVisitRecorder(
            RestaurantVisitRepository visits, @Qualifier("adminTransactionTemplate") TransactionTemplate transaction) {
        this.visits = visits;
        this.transaction = transaction;
    }

    @ApplicationModuleListener
    void on(TableVisitEnded event) {
        event.servedCustomers().forEach(customerId ->
            transaction.executeWithoutResult(status -> ateAtTheTable(customerId, event)));
    }

    @ApplicationModuleListener
    void on(BookingAttendanceRecorded event) {
        transaction.executeWithoutResult(status -> attended(event));
    }

    private void ateAtTheTable(UUID customerId, TableVisitEnded event) {
        visits.lockStaysOf(customerId, event.locationId());
        if (visits.findByTableVisit(event.visitId(), customerId).isPresent()) {
            return;
        }
        var visit = visits.findBookedStayDuring(customerId, event.locationId(), event.openedAt(), event.closedAt())
            .map(stay -> stay.atTheTable(event.visitId(), event.openedAt(), event.closedAt(), event.leftUnpaid()))
            .orElseGet(() -> new RestaurantVisit(
                UUID.randomUUID(), customerId, event.businessId(), event.locationId(), event.businessName(),
                event.visitId(), null, event.openedAt(), event.closedAt(), event.leftUnpaid()));
        visits.save(visit);
    }

    private void attended(BookingAttendanceRecorded event) {
        visits.lockStaysOf(event.customerId(), event.locationId());
        var known = visits.findByBooking(event.bookingId());
        if (!event.arrived()) {
            known.ifPresent(this::forgetBooking);
            return;
        }
        var visit = known
            .or(() -> visits.findTableStayDuring(
                event.customerId(), event.locationId(), event.arrivedFrom(), event.endsAt()))
            .map(stay -> stay.booked(event.bookingId(), event.arrivedFrom(), event.endsAt()))
            .orElseGet(() -> new RestaurantVisit(
                UUID.randomUUID(), event.customerId(), event.businessId(), event.locationId(), event.businessName(),
                null, event.bookingId(), event.arrivedFrom(), event.endsAt(), false));
        visits.save(visit);
    }

    private void forgetBooking(RestaurantVisit visit) {
        if (visit.tableVisitId() == null) {
            visits.deleteUnreviewed(visit.id());
        } else {
            visits.save(visit.withoutBooking());
        }
    }
}
