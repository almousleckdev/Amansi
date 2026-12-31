package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingService;
import com.amansi.booking.application.BookingSlotService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer")
public class BookingController {

    private static final int MAX_PAGE_SIZE = 50;

    private final BookingService bookings;
    private final BookingSlotService slots;

    public BookingController(BookingService bookings, BookingSlotService slots) {
        this.bookings = bookings;
        this.slots = slots;
    }

    @GetMapping("/storefront/locations/{locationId}/booking-slots")
    public List<SlotResponse> slots(
            @PathVariable UUID locationId, @RequestParam LocalDate date, @RequestParam int partySize,
            @RequestParam(required = false) @Nullable UUID excludingBookingId) {
        return slots.slotsFor(locationId, date, partySize, excludingBookingId).stream().map(SlotResponse::from).toList();
    }

    @PostMapping("/bookings")
    @ResponseStatus(HttpStatus.CREATED)
    public BookingResponse create(@Valid @RequestBody CreateBookingRequest request) {
        return BookingResponse.from(bookings.request(currentCustomerId(), request.toNewBooking()));
    }

    @GetMapping("/bookings")
    public Page<BookingResponse> list(
            @RequestParam(required = false) @Nullable UUID locationId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return bookings.list(locationId, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(BookingResponse::from);
    }

    @GetMapping("/bookings/{bookingId}")
    public BookingResponse get(@PathVariable UUID bookingId) {
        return BookingResponse.from(bookings.get(bookingId));
    }

    @DeleteMapping("/bookings/{bookingId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID bookingId) {
        bookings.delete(bookingId);
    }

    @PutMapping("/bookings/{bookingId}")
    public BookingResponse revise(@PathVariable UUID bookingId, @Valid @RequestBody ReviseBookingRequest request) {
        return BookingResponse.from(bookings.revise(bookingId, request.toRevision()));
    }

    @PostMapping("/bookings/{bookingId}/cancel")
    public BookingResponse cancel(@PathVariable UUID bookingId, @Valid @RequestBody ReasonRequest request) {
        return BookingResponse.from(bookings.cancel(bookingId, request.reason()));
    }

    @PostMapping("/bookings/{bookingId}/confirm")
    public BookingResponse confirm(@PathVariable UUID bookingId) {
        return BookingResponse.from(bookings.confirm(bookingId));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
