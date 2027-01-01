package com.amansi.booking.interfaces;

import com.amansi.booking.application.VendorBookingService;
import com.amansi.booking.domain.Booking;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.List;
import java.util.Objects;

@Component
class VendorBookingAssembler {

    private final VendorBookingService bookings;
    private final CustomerProfileService customers;
    private final Clock clock;

    VendorBookingAssembler(VendorBookingService bookings, CustomerProfileService customers, Clock clock) {
        this.bookings = bookings;
        this.customers = customers;
        this.clock = clock;
    }

    VendorBookingResponse describe(Booking booking) {
        return describe(List.of(booking)).getFirst();
    }

    List<VendorBookingResponse> describe(List<Booking> described) {
        var ids = described.stream().map(Booking::id).toList();
        var tables = bookings.tablesOf(ids);
        var visits = bookings.visitsBefore(ids);
        var clients = customers.summariesOf(described.stream().map(Booking::customerId).filter(Objects::nonNull).distinct().toList());
        var now = clock.instant();
        return described.stream()
            .map(booking -> VendorBookingResponse.from(
                booking, tables.getOrDefault(booking.id(), List.of()), clients.get(booking.customerId()),
                visits.getOrDefault(booking.id(), 0),
                booking.attendanceActionsAt(now, BookingLocationQueryService.operatingZone())))
            .toList();
    }
}
