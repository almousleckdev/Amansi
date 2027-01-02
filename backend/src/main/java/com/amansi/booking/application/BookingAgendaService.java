package com.amansi.booking.application;

import com.amansi.booking.domain.BookingAgendaReader;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.TableWatchCounter;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDate;
import java.util.UUID;

@Service
public class BookingAgendaService {

    private final BookingRepository bookings;
    private final BookingAgendaReader agenda;
    private final TableWatchCounter watches;
    private final BookingLocationQueryService locations;
    private final Clock clock;

    public BookingAgendaService(
            BookingRepository bookings, BookingAgendaReader agenda, TableWatchCounter watches,
            BookingLocationQueryService locations, Clock clock) {
        this.bookings = bookings;
        this.agenda = agenda;
        this.watches = watches;
        this.locations = locations;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public BookingAgenda of(UUID locationId, @Nullable LocalDate date) {
        var zone = BookingLocationQueryService.operatingZone();
        var today = LocalDate.ofInstant(clock.instant(), zone);
        var day = date == null ? today : date;
        var seating = locations.seatingOfOwnLocation(locationId);
        var ofTheDay = agenda.acceptedStartingBetween(
            locationId, day.atStartOfDay(zone).toInstant(), day.plusDays(1).atStartOfDay(zone).toInstant());
        return new BookingAgenda(
            day, seating.seatsInUse(), seating.tables().size(), watches.waitingFor(locationId, day),
            agenda.bookedDaysFrom(locationId, today.atStartOfDay(zone).toInstant(), zone),
            bookings.findAll(ofTheDay));
    }
}
