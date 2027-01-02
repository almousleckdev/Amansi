package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingArrivalService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/customer/booking-arrivals")
public class BookingArrivalController {

    private final BookingArrivalService arrivals;
    private final CustomerBookingAssembler assembler;

    public BookingArrivalController(BookingArrivalService arrivals, CustomerBookingAssembler assembler) {
        this.arrivals = arrivals;
        this.assembler = assembler;
    }

    @PostMapping
    public BookingArrivalResponse arrive(@Valid @RequestBody BookingArrivalRequest request) {
        var customerId = AuthenticatedActorContext.current().orElseThrow().accountId();
        var arrival = arrivals.arrive(customerId, request.tableCode());
        var booking = arrival.booking();
        return new BookingArrivalResponse(
            arrival.outcome().name(), booking == null ? null : assembler.describe(booking));
    }
}
